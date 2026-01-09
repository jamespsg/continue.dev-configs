# PowerShell script to disable VSCode GitHub Copilot
# Run this script to prevent conflicts with Continue

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [switch]$Force
)

# Color output functions
function Write-Success { param($Message) Write-Host $Message -ForegroundColor Green }
function Write-Info { param($Message) Write-Host $Message -ForegroundColor Cyan }
function Write-Warning { param($Message) Write-Host $Message -ForegroundColor Yellow }
function Write-ErrorMsg { param($Message) Write-Host $Message -ForegroundColor Red }

Write-Info "`n=========================================="
Write-Info "VSCode Copilot Disable Script"
Write-Info "=========================================="

# Determine VSCode settings path
$vscodeSettingsPath = Join-Path $env:APPDATA "Code\User\settings.json"

# Check if VSCode settings file exists
if (-not (Test-Path $vscodeSettingsPath)) {
    Write-Warning "VSCode settings file not found at: $vscodeSettingsPath"
    Write-Info "Creating new settings file..."
    
    # Create directory if it doesn't exist
    $settingsDir = Split-Path $vscodeSettingsPath -Parent
    if (-not (Test-Path $settingsDir)) {
        New-Item -ItemType Directory -Path $settingsDir -Force | Out-Null
    }
    
    # Create minimal settings file
    $newSettings = @{
        "github.copilot.enable" = @{
            "*" = $false
        }
    }
    
    $newSettings | ConvertTo-Json -Depth 3 | Set-Content -Path $vscodeSettingsPath -Encoding UTF8
    Write-Success "Created new settings file with Copilot disabled"
    exit 0
}

Write-Info "Found existing VSCode settings file"

try {
    # Read existing settings
    $settingsContent = Get-Content -Path $vscodeSettingsPath -Raw -Encoding UTF8
    $settings = $settingsContent | ConvertFrom-Json -AsHashtable
    
    # Check if Copilot is already disabled
    if ($settings.ContainsKey("github.copilot.enable") -and 
        $settings["github.copilot.enable"] -is [hashtable] -and
        $settings["github.copilot.enable"]["*"] -eq $false) {
        
        Write-Success "GitHub Copilot is already disabled in VSCode settings"
        exit 0
    }
    
    # Ask for confirmation unless Force is used
    if (-not $Force) {
        Write-Warning "This will disable GitHub Copilot in VSCode"
        $response = Read-Host "Continue? (y/N)"
        if ($response -notmatch '^[Yy]') {
            Write-Info "Operation cancelled. Use -Force parameter to skip confirmation."
            exit 0
        }
    }
    
    # Add or update Copilot setting
    $settings["github.copilot.enable"] = @{
        "*" = $false
    }
    
    # Write updated settings back to file
    $settings | ConvertTo-Json -Depth 10 | Set-Content -Path $vscodeSettingsPath -Encoding UTF8
    Write-Success "Successfully disabled GitHub Copilot in VSCode settings"
    
} catch {
    Write-ErrorMsg "Error processing settings file: $_"
    Write-Info "You may need to manually add this to your VSCode settings.json:"
    Write-Host '  "github.copilot.enable": { "*": false }' -ForegroundColor White
    exit 1
}

Write-Info "`n=========================================="
Write-Info "Copilot Disable Complete!"
Write-Info "=========================================="

Write-Success "`nGitHub Copilot has been disabled in VSCode"
Write-Info "`nNext steps:"
Write-Host "  1. Restart VSCode to apply the changes" -ForegroundColor White
Write-Host "  2. Verify Copilot is disabled in VSCode settings" -ForegroundColor White
Write-Host "  3. Continue will now work without conflicts" -ForegroundColor White

Write-Info "`n=========================================="
