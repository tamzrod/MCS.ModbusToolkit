[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Installer
)

$ErrorActionPreference = 'Stop'
$logDir = Join-Path $env:RUNNER_TEMP 'mcs-smoke'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
try { Start-Transcript -Path (Join-Path $logDir 'smoke.log') -Force | Out-Null } catch {}

$services = @('MCS-MMA2', 'MCS-Simulator', 'MCS-Replicator')
$required = @(
  'nssm.exe',
  'mma2.exe',
  'mma2-supervisor.exe',
  'modbus-simulator-runtime.exe',
  'modbus-replicator-runtime.exe'
)

function Wait-Until {
  param([scriptblock]$Condition, [int]$TimeoutSeconds, [string]$Description)
  $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
  do {
    if (& $Condition) { return }
    Start-Sleep -Seconds 2
  } while ((Get-Date) -lt $deadline)
  throw "Timed out waiting for $Description"
}

function Find-InstallDir {
  $roots = @(
    'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall',
    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
  )
  $candidates = @()
  foreach ($root in $roots) {
    if (Test-Path $root) {
      $candidates += Get-ChildItem $root | ForEach-Object {
        $props = Get-ItemProperty $_.PSPath
        if ($props.DisplayName -eq 'MCS Modbus Toolkit') { $props.InstallLocation }
      }
    }
  }
  $candidates += (Join-Path $env:ProgramFiles 'MCS Modbus Toolkit')
  if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'MCS Modbus Toolkit') }
  foreach ($candidate in $candidates) {
    if ($candidate -and (Test-Path (Join-Path $candidate 'MCS Modbus Toolkit.exe'))) { return $candidate }
  }
  return $null
}

try {
  $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  if (-not $isAdmin) { throw 'Smoke test requires an elevated Windows runner' }

  if (-not (Test-Path $Installer)) { throw "Installer not found: $Installer" }
  Write-Host "Installer: $Installer"

  foreach ($name in $services) {
    if (Get-Service -Name $name -ErrorAction SilentlyContinue) { throw "Service $name already exists before install" }
  }

  Write-Host 'Installing silently...'
  $install = Start-Process -FilePath $Installer -ArgumentList '/S' -Wait -PassThru
  Write-Host "Installer exit code: $($install.ExitCode)"
  if ($install.ExitCode -ne 0) { throw "Installer failed with exit code $($install.ExitCode)" }

  $installDir = $null
  Wait-Until -TimeoutSeconds 120 -Description 'installed application directory' -Condition {
    $script:installDir = Find-InstallDir
    return [bool]$script:installDir
  }
  Write-Host "Installed at: $installDir"

  foreach ($name in $required) {
    $path = Join-Path $installDir "resources\bin\$name"
    if (-not (Test-Path $path)) { throw "Installed payload is missing resources\bin\$name" }
    Write-Host "Installed resources\bin\$name ($((Get-Item $path).Length) bytes)"
  }

  Wait-Until -TimeoutSeconds 120 -Description 'MCS services to be registered' -Condition {
    foreach ($name in $services) {
      if (-not (Get-Service -Name $name -ErrorAction SilentlyContinue)) { return $false }
    }
    return $true
  }
  foreach ($name in $services) {
    Write-Host "Service $name status: $((Get-Service -Name $name).Status)"
  }
  Wait-Until -TimeoutSeconds 120 -Description 'MCS services to be running' -Condition {
    foreach ($name in $services) {
      $svc = Get-Service -Name $name -ErrorAction SilentlyContinue
      if (-not $svc -or $svc.Status -ne 'Running') { return $false }
    }
    return $true
  }

  Write-Host 'Launching application...'
  $stdout = Join-Path $logDir 'app.stdout.log'
  $stderr = Join-Path $logDir 'app.stderr.log'
  $app = Start-Process -FilePath (Join-Path $installDir 'MCS Modbus Toolkit.exe') -ArgumentList '--disable-gpu' -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
  Start-Sleep -Seconds 15
  $app.Refresh()
  if ($app.HasExited) { throw "Application exited during launch with code $($app.ExitCode)" }
  Write-Host "Application running (pid $($app.Id))"
  Stop-Process -Id $app.Id -Force
  Get-Process -Name 'MCS Modbus Toolkit' -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Seconds 3

  Write-Host 'Uninstalling silently...'
  $uninstaller = Join-Path $installDir 'Uninstall MCS Modbus Toolkit.exe'
  if (-not (Test-Path $uninstaller)) { throw "Uninstaller not found: $uninstaller" }
  $uninstall = Start-Process -FilePath $uninstaller -ArgumentList '/S' -Wait -PassThru
  Write-Host "Uninstaller exit code: $($uninstall.ExitCode)"
  if ($uninstall.ExitCode -ne 0) { throw "Uninstaller failed with exit code $($uninstall.ExitCode)" }

  Wait-Until -TimeoutSeconds 180 -Description 'application files to be removed' -Condition {
    return -not (Test-Path (Join-Path $installDir 'MCS Modbus Toolkit.exe'))
  }
  Wait-Until -TimeoutSeconds 180 -Description 'MCS services to be removed' -Condition {
    foreach ($name in $services) {
      if (Get-Service -Name $name -ErrorAction SilentlyContinue) { return $false }
    }
    return $true
  }
  Write-Host 'Smoke test passed'
}
finally {
  try { Stop-Transcript | Out-Null } catch {}
}
