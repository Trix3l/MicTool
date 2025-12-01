# Unmute microphone - download and use AudioDeviceCmdlets module automatically
# Completely unattended - no user interaction required

$ErrorActionPreference = "Continue"

# Function to install AudioDeviceCmdlets module automatically
function Install-AudioDeviceCmdletsIfNeeded {
    $module = Get-Module -ListAvailable -Name AudioDeviceCmdlets
    if ($module) {
        Import-Module AudioDeviceCmdlets -Force -ErrorAction SilentlyContinue
        return $true
    }
    
    # Try to install module automatically (unattended)
    try {
        # Check if NuGet is available
        $nuget = Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue
        if (-not $nuget) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser -ErrorAction SilentlyContinue | Out-Null
        }
        
        # Install module silently with -AcceptLicense
        Install-Module -Name AudioDeviceCmdlets -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck -AcceptLicense -ErrorAction Stop
        Import-Module AudioDeviceCmdlets -Force -ErrorAction Stop
        return $true
    } catch {
        Write-Host "Failed to install module: $_"
        return $false
    }
}

# Try to use AudioDeviceCmdlets
if (Install-AudioDeviceCmdletsIfNeeded) {
    try {
        $device = Get-AudioDevice -List | Where-Object { $_.Type -eq 'Capture' -and $_.Default -eq $true }
        if ($device) {
            Set-AudioDevice -Index $device.Index -Mute $false -ErrorAction Stop
            Set-AudioDevice -Index $device.Index -Volume 100 -ErrorAction Stop
            Write-Host "OK"
            exit 0
        } else {
            Write-Host "Error: No default capture device found"
            exit 1
        }
    } catch {
        Write-Host "Error: $_"
        Write-Host "Stack: $($_.ScriptStackTrace)"
        exit 1
    }
} else {
    Write-Host "Error: Could not load AudioDeviceCmdlets module"
    exit 1
}
