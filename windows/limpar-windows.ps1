# Cleans up the Windows VM used only to configure peripherals (winvm).
# Run in an administrator PowerShell; served to the VM by `winvm script`.
# Removes the preinstalled apps, ads, Copilot, widgets and telemetry, and
# tunes the VM to stay light. Keeps Store, Edge, Notepad, Calculator, Paint,
# Photos, Terminal and Snipping Tool (useful for installing vendor software).
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host 'Abra o PowerShell como administrador e rode de novo.' -ForegroundColor Red; return }
$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'

function Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

function Set-Reg($path, $name, $value, $type = 'DWord') {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    New-ItemProperty -Path $path -Name $name -Value $value -PropertyType $type -Force | Out-Null
}

# --- preinstalled apps --------------------------------------------------------
Step 'Removendo apps pré-instalados'
$remove = @(
    'Microsoft.BingNews', 'Microsoft.BingWeather', 'Microsoft.BingSearch',
    'Microsoft.GetHelp', 'Microsoft.Getstarted', 'Microsoft.MicrosoftOfficeHub',
    'Microsoft.MicrosoftSolitaireCollection', 'Microsoft.MicrosoftStickyNotes',
    'Microsoft.People', 'Microsoft.PowerAutomateDesktop', 'Microsoft.Todos',
    'Microsoft.WindowsAlarms', 'Microsoft.WindowsCamera', 'microsoft.windowscommunicationsapps',
    'Microsoft.WindowsFeedbackHub', 'Microsoft.WindowsMaps', 'Microsoft.WindowsSoundRecorder',
    'Microsoft.Xbox.TCUI', 'Microsoft.XboxApp', 'Microsoft.XboxGameOverlay',
    'Microsoft.XboxGamingOverlay', 'Microsoft.XboxIdentityProvider', 'Microsoft.XboxSpeechToTextOverlay',
    'Microsoft.GamingApp', 'Microsoft.YourPhone', 'Microsoft.ZuneMusic', 'Microsoft.ZuneVideo',
    'Microsoft.549981C3F5F10', 'Microsoft.Windows.DevHome', 'Microsoft.OutlookForWindows',
    'Microsoft.Copilot', 'Microsoft.Windows.Copilot', 'Microsoft.MicrosoftJournal',
    'Microsoft.Windows.Ai.Copilot.Provider', 'Microsoft.Edge.GameAssist',
    'MicrosoftCorporationII.QuickAssist', 'MicrosoftCorporationII.MicrosoftFamily',
    'MicrosoftTeams', 'MSTeams', 'Clipchamp.Clipchamp', 'Microsoft.Wallet',
    'Microsoft.MixedReality.Portal', 'Microsoft.SkypeApp', 'Microsoft.Office.OneNote',
    'Disney.37853FC22B2CE', 'SpotifyAB.SpotifyMusic', '*CandyCrush*', '*Facebook*',
    '*Instagram*', '*TikTok*', '*Twitter*', '*LinkedIn*', '*Netflix*', '*PrimeVideo*'
)
foreach ($name in $remove) {
    Get-AppxPackage -AllUsers -Name $name | ForEach-Object {
        Write-Host "    $($_.Name)"
        Remove-AppxPackage -Package $_.PackageFullName -AllUsers
    }
    # and from the image, so they don't come back for new users
    Get-AppxProvisionedPackage -Online | Where-Object DisplayName -like $name |
        Remove-AppxProvisionedPackage -Online | Out-Null
}

Step 'Removendo o OneDrive'
Get-Process OneDrive | Stop-Process -Force
foreach ($exe in "$env:SystemRoot\System32\OneDriveSetup.exe", "$env:SystemRoot\SysWOW64\OneDriveSetup.exe") {
    if (Test-Path $exe) { Start-Process $exe '/uninstall' -Wait }
}
winget uninstall --id Microsoft.OneDrive --silent --accept-source-agreements | Out-Null

# --- ads, suggestions, Copilot, widgets ---------------------------------------
Step 'Desligando anúncios, sugestões, Copilot e widgets'
$cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
foreach ($n in 'ContentDeliveryAllowed', 'OemPreInstalledAppsEnabled', 'PreInstalledAppsEnabled',
               'PreInstalledAppsEverEnabled', 'SilentInstalledAppsEnabled', 'SoftLandingEnabled',
               'SubscribedContentEnabled', 'SystemPaneSuggestionsEnabled',
               'SubscribedContent-338388Enabled', 'SubscribedContent-338389Enabled',
               'SubscribedContent-338393Enabled', 'SubscribedContent-353694Enabled',
               'SubscribedContent-353696Enabled', 'SubscribedContent-310093Enabled') {
    Set-Reg $cdm $n 0
}
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent' 'DisableWindowsConsumerFeatures' 1
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent' 'DisableConsumerAccountStateContent' 1
Set-Reg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI' 'DisableAIDataAnalysis' 1
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-Reg $adv 'TaskbarDa' 0            # widgets button
Set-Reg $adv 'TaskbarMn' 0            # chat button
Set-Reg $adv 'ShowCopilotButton' 0
Set-Reg $adv 'Start_IrisRecommendations' 0
Set-Reg $adv 'Start_AccountNotifications' 0
Set-Reg $adv 'HideFileExt' 0          # show file extensions
Set-Reg $adv 'LaunchTo' 1             # Explorer opens "This PC"
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' 'SearchboxTaskbarMode' 1
Set-Reg 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 1   # no Bing in Start
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement' 'ScoobeSystemSettingEnabled' 0

# --- telemetry -----------------------------------------------------------------
Step 'Reduzindo a telemetria'
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 0
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo' 'DisabledByGroupPolicy' 1
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 0
foreach ($svc in 'DiagTrack', 'dmwappushservice') {
    Stop-Service $svc -Force; Set-Service $svc -StartupType Disabled
}
foreach ($task in 'Microsoft Compatibility Appraiser', 'ProgramDataUpdater', 'Consolidator', 'UsbCeip') {
    Get-ScheduledTask -TaskName $task | Disable-ScheduledTask | Out-Null
}

# --- lighter VM -----------------------------------------------------------------
Step 'Deixando a VM mais leve'
powercfg /hibernate off
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 0
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0
Set-Reg 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0' 'String'
Set-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 2
Set-Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0
Set-Service SysMain -StartupType Disabled; Stop-Service SysMain -Force
Set-Service WSearch -StartupType Manual

Step 'Pronto. Reiniciando o Explorer'
Stop-Process -Name explorer -Force
Write-Host "`nLimpeza concluída. Reinicie o Windows quando puder." -ForegroundColor Green
