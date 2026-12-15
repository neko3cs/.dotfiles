#Requires -RunAsAdministrator
#Requires -Version 7.0
#Requires -Module Dism
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Set-WindowsDefaults {
  # HKCU belongs to the account running this bootstrap.
  $CurrentVersion = 'Software\Microsoft\Windows\CurrentVersion'
  $Preferences = @(
    @{
      Path = "$CurrentVersion\Themes\Personalize"
      Kind = 'DWord'
      Values = @{
        AppsUseLightTheme = 1
        SystemUsesLightTheme = 1
      }
    }
    @{
      Path = "$CurrentVersion\Explorer\Advanced"
      Kind = 'DWord'
      Values = @{
        TaskbarAl = 0       # Align the taskbar to the left.
        TaskbarDa = 0       # Hide the Widgets button.
        HideFileExt = 0     # Show file extensions.
        Hidden = 1          # Show hidden files and folders.
        AutoCheckSelect = 1 # Show item check boxes.
      }
    }
    @{
      Path = 'Control Panel\Mouse'
      Kind = 'String'
      Values = @{
        MouseSensitivity = '20'
        MouseSpeed = '0'     # Disable Enhance pointer precision.
        MouseThreshold1 = '0'
        MouseThreshold2 = '0'
      }
    }
    @{
      Path = 'Control Panel\Desktop'
      Kind = 'String'
      Values = @{ WheelScrollLines = '5' }
    }
    @{
      Path = "$CurrentVersion\PrecisionTouchPad"
      Kind = 'DWord'
      Values = @{
        CursorSpeed = 20
        RightClickZoneEnabled = 0
      }
    }
  )

  $CurrentUser = [Microsoft.Win32.Registry]::CurrentUser
  $Changed = $false
  foreach ($Preference in $Preferences) {
    $Key = $CurrentUser.OpenSubKey($Preference.Path, $true)
    if ($null -eq $Key) {
      $Key = $CurrentUser.CreateSubKey($Preference.Path)
    }
    try {
      $Kind = [Microsoft.Win32.RegistryValueKind]$Preference.Kind
      foreach ($Entry in $Preference.Values.GetEnumerator()) {
        $Actual = $Key.GetValue($Entry.Key)
        if ($null -eq $Actual -or $Key.GetValueKind($Entry.Key) -ne $Kind -or $Actual -ne $Entry.Value) {
          $Key.SetValue($Entry.Key, $Entry.Value, $Kind)
          $Changed = $true
        }
      }
    } finally {
      $Key.Dispose()
    }
  }

  if ($Changed) {
    Write-Host 'Windows preferences saved. Sign out and back in to apply all changes.'
  }
}

function Set-Wsl2Fedora {
  $env:WSL_UTF8 = "1"
  $Distro = "FedoraLinux-43"
  $Installed = (wsl --list --quiet) | ForEach-Object { $_.Trim() }
  if ($Installed -notcontains $Distro) {
    wsl --install --no-launch --distribution $Distro
  } else {
    Write-Host "'$Distro' is already installed."
  }
  wsl --set-default $Distro
  wsl --set-default-version 2
}
function Invoke-EnableWindowsOptionalFeature {
  $OptionalFeatures = @(
    "Microsoft-Hyper-V-All"
    "Containers-DisposableClientVM"
    "Microsoft-Windows-Subsystem-Linux"
    "VirtualMachinePlatform"
    "IIS-WebServerRole"
    "IIS-WebServer"
    "IIS-ManagementConsole"
  )
  $RebootRequired = $false
  foreach ($Feature in $OptionalFeatures) {
    $info = Get-WindowsOptionalFeature -Online -FeatureName $Feature
    if ($null -eq $info) {
      Write-Warning "Feature '$Feature' was not found."
      continue
    }
    switch ($info.State) {
      'Enabled' {
        Write-Host "'$Feature' is already enabled."
      }
      'EnablePending' {
        Write-Host "'$Feature' is pending enable. Reboot required."
        $RebootRequired = $true
      }
      default {
        Write-Host "Enabling '$Feature'..."
        Enable-WindowsOptionalFeature -Online -FeatureName $Feature -NoRestart -All:($Feature -eq 'Containers-DisposableClientVM')
        $RebootRequired = $true
        Write-Host "'$Feature' has been enabled."
      }
    }
  }
  if ($RebootRequired) {
    Write-Output "Please restart OS..."
  }
}
function Install-GoTools {
  if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    Write-Warning 'go is not installed. Skipping go-tools.txt.'
    return
  }
  Get-Content (Join-Path $PSScriptRoot 'go-tools.txt') | Where-Object { $_.Trim() } | ForEach-Object {
    go install $_.Trim()
  }
}
function Install-DotnetTools {
  if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Warning 'dotnet is not installed. Skipping dotnet-tools.txt.'
    return
  }
  Get-Content (Join-Path $PSScriptRoot 'dotnet-tools.txt') | Where-Object { $_.Trim() } | ForEach-Object {
    dotnet tool update --global $_.Trim()
  }
}
function Install-CargoTools {
  if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Warning 'cargo is not installed. Skipping cargo-tools.txt.'
    return
  }
  Get-Content (Join-Path $PSScriptRoot 'cargo-tools.txt') | Where-Object { $_.Trim() } | ForEach-Object {
    $cargoArgs = $_.Trim() -split '\s+'
    cargo install --locked @cargoArgs
  }
}
function Install-AgentSkills {
  if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
    Write-Warning 'npx is not installed. Skipping agent-skills.txt.'
    return
  }
  Get-Content (Join-Path $PSScriptRoot 'agent-skills.txt') | Where-Object { $_.Trim() } | ForEach-Object {
    $skillArgs = $_.Trim() -split '\s+'
    npx --yes skills add @skillArgs -g -y
  }
}

try {
  Get-Command winget -ErrorAction Stop | Out-Null
} catch {
  Write-Error 'winget is not installed. Please install it from Microsoft Store.'
}
try {
  Get-Command git -ErrorAction Stop | Out-Null
} catch {
  Write-Error "git is not installed. Install it with:`nwinget install --silent --exact --id Git.Git"
}

Set-WindowsDefaults
(Get-Content (Join-Path $PSScriptRoot 'msstore-apps.json') | ConvertFrom-Json).Apps.Id | ForEach-Object { store install $_ }
winget import `
  --import-file (Join-Path $PSScriptRoot 'winget-package.json') `
  --ignore-unavailable `
  --accept-package-agreements `
  --accept-source-agreements
$env:PATH = @(
  [Environment]::GetEnvironmentVariable('Path', 'Machine')
  [Environment]::GetEnvironmentVariable('Path', 'User')
) -join ';'
. (Join-Path $PSScriptRoot 'Set-DotFiles.ps1')
Install-GoTools
Install-DotnetTools
Install-CargoTools
Install-AgentSkills
. (Join-Path $PSScriptRoot 'Set-Completions.ps1')
Set-Wsl2Fedora
Invoke-EnableWindowsOptionalFeature

if (Test-Path $PROFILE) {
  . $PROFILE
}
