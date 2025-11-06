param(
    [Parameter(Mandatory = $false)]
    [ValidateSet('On', 'Off')]
    [string]$BluetoothStatus
)

# Ensure Bluetooth service is running
$btService = Get-Service bthserv -ErrorAction SilentlyContinue
if ($btService.Status -ne 'Running') {
    Start-Service bthserv
}

# Load WinRT types
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[Windows.Devices.Radios.Radio,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Radios.RadioAccessStatus,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null
[Windows.Devices.Radios.RadioState,Windows.System.Devices,ContentType=WindowsRuntime] | Out-Null

# Generic Await function for IAsyncOperation<T>
$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() |
    Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]

function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    return $netTask.Result
}

# Request access
Await ([Windows.Devices.Radios.Radio]::RequestAccessAsync()) ([Windows.Devices.Radios.RadioAccessStatus]) | Out-Null

# Get radios
$radios = Await ([Windows.Devices.Radios.Radio]::GetRadiosAsync()) ([System.Collections.Generic.IReadOnlyList[Windows.Devices.Radios.Radio]])

# Find Bluetooth radio
$bluetooth = $radios | Where-Object { $_.Kind -eq 'Bluetooth' }
if (-not $bluetooth) {
    Write-Error "No Bluetooth radio found on this device."
    exit 1
}

# Determine target state (toggle if not specified)
if (-not $BluetoothStatus) {
    $BluetoothStatus = if ($bluetooth.State -eq 'On') { 'Off' } else { 'On' }
}

# Set Bluetooth state
Await ($bluetooth.SetStateAsync($BluetoothStatus)) ([Windows.Devices.Radios.RadioAccessStatus]) | Out-Null

# Confirm
Write-Host "Bluetooth turned $BluetoothStatus successfully."
