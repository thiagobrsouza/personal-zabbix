$RebootRequired = $false

try {
    $SystemInfo = New-Object -ComObject Microsoft.Update.SystemInfo
    if ($SystemInfo.RebootRequired) { $RebootRequired = $true }
} catch {}

$RegPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
)
foreach ($p in $RegPaths) {
    if (Test-Path $p) { $RebootRequired = $true }
}

if ($RebootRequired) { Write-Output 1 } else { Write-Output 0 }