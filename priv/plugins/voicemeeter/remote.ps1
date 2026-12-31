$ErrorActionPreference = 'Stop'
$dllPath = $args[0]
$loggedIn = $false
$parametersChanged = $false
$macroButtonsChanged = $false
$pollCount = 0

function Send-Response($response) {
    [Console]::Out.WriteLine(($response | ConvertTo-Json -Compress -Depth 4))
    [Console]::Out.Flush()
}

function Get-EngineStatus {
    $type = 0
    $result = [VoicemeeterRemote]::VBVMR_GetVoicemeeterType([ref]$type)

    if ($result -ne 0 -or $type -lt 1 -or $type -gt 3) {
        return @{ running = $false; type = 0 }
    }

    return @{ running = $true; type = $type }
}

try {
    if (-not (Test-Path -LiteralPath $dllPath -PathType Leaf)) {
        throw "Voicemeeter Remote API DLL not found: $dllPath"
    }

    $dllDirectory = Split-Path -Parent $dllPath

    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class VoicemeeterKernel {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool SetDllDirectory(string path);
}

public static class VoicemeeterRemote {
    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Login();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Logout();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_GetVoicemeeterType(out int type);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_RunVoicemeeter(int type);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string name, out float value);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string name, float value);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameters(string script);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_IsParametersDirty();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_MacroButton_GetStatus(int button, out float value, int bitmode);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_MacroButton_SetStatus(int button, float value, int bitmode);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_MacroButton_IsDirty();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_GetLevel(int type, int channel, out float value);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Input_GetDeviceNumber();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_Input_GetDeviceDescA(int index, out int type, System.Text.StringBuilder name, System.Text.StringBuilder hardwareId);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_Output_GetDeviceNumber();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_Output_GetDeviceDescA(int index, out int type, System.Text.StringBuilder name, System.Text.StringBuilder hardwareId);
}
"@

    if (-not [VoicemeeterKernel]::SetDllDirectory($dllDirectory)) {
        throw "Could not set the Voicemeeter DLL directory"
    }

    $loginResult = [VoicemeeterRemote]::VBVMR_Login()
    if ($loginResult -lt 0) {
        throw "VBVMR_Login failed with code $loginResult"
    }

    $loggedIn = $true
    $engine = Get-EngineStatus

    if ($engine.running) {
        $initialParameterState = [VoicemeeterRemote]::VBVMR_IsParametersDirty()
        if ($initialParameterState -ge 0) {
            $parametersChanged = ($initialParameterState -ne 0)
        }
        elseif ($initialParameterState -ne -2) {
            throw "VBVMR_IsParametersDirty failed with code $initialParameterState"
        }

        $initialMacroButtonState = [VoicemeeterRemote]::VBVMR_MacroButton_IsDirty()
        if ($initialMacroButtonState -ge 0) {
            $macroButtonsChanged = ($initialMacroButtonState -ne 0)
        }
        elseif ($initialMacroButtonState -ne -2) {
            throw "VBVMR_MacroButton_IsDirty failed with code $initialMacroButtonState"
        }
    }

    Send-Response @{
        id = 'ready'
        ok = $true
        login = $loginResult
        running = $engine.running
        type = $engine.type
    }

    $stop = $false

    while (-not $stop) {
        $line = [Console]::In.ReadLine()
        if ($null -eq $line) {
            break
        }

        try {
            $request = ConvertFrom-Json -InputObject $line
            $id = [string]$request.id

            switch ([string]$request.op) {
                'status' {
                    $engine = Get-EngineStatus
                    Send-Response @{
                        id = $id
                        ok = $true
                        running = $engine.running
                        type = $engine.type
                    }
                }

                'run' {
                    $result = [VoicemeeterRemote]::VBVMR_RunVoicemeeter([int]$request.type)
                    if ($result -lt 0) { throw "VBVMR_RunVoicemeeter failed with code $result" }
                    Send-Response @{ id = $id; ok = $true; code = $result }
                }

                'get' {
                    # Wait until Voicemeeter has finished publishing its latest parameter state.
                    $attempt = 0
                    do {
                        $dirty = [VoicemeeterRemote]::VBVMR_IsParametersDirty()
                        if ($dirty -lt 0 -and $dirty -ne -2) {
                            throw "VBVMR_IsParametersDirty failed with code $dirty"
                        }
                        if ($dirty -gt 0) {
                            $parametersChanged = $true
                            Start-Sleep -Milliseconds 10
                        }
                        $attempt++
                    } while ($dirty -gt 0 -and $attempt -lt 10)

                    if ($dirty -gt 0) {
                        throw "Voicemeeter parameters are still being updated"
                    }

                    $value = [single]0
                    $result = [VoicemeeterRemote]::VBVMR_GetParameterFloat(
                        [string]$request.parameter,
                        [ref]$value
                    )

                    if ($result -lt 0) {
                        throw "VBVMR_GetParameterFloat failed with code $result"
                    }

                    Send-Response @{ id = $id; ok = $true; value = $value }
                }

                'set' {
                    $result = [VoicemeeterRemote]::VBVMR_SetParameterFloat(
                        [string]$request.parameter,
                        [single]$request.value
                    )

                    if ($result -lt 0) {
                        throw "VBVMR_SetParameterFloat failed with code $result"
                    }

                    Send-Response @{ id = $id; ok = $true }
                }

                'script' {
                    $result = [VoicemeeterRemote]::VBVMR_SetParameters([string]$request.script)
                    if ($result -lt 0) { throw "VBVMR_SetParameters failed with code $result" }
                    Send-Response @{ id = $id; ok = $true; code = $result }
                }

                'poll' {
                    $parameterResult = [VoicemeeterRemote]::VBVMR_IsParametersDirty()
                    if ($parameterResult -lt 0 -and $parameterResult -ne -2) {
                        throw "VBVMR_IsParametersDirty failed with code $parameterResult"
                    }
                    if ($parameterResult -gt 0) { $parametersChanged = $true }

                    $pollCount++
                    if (($pollCount % 5) -eq 0) {
                        $macroResult = [VoicemeeterRemote]::VBVMR_MacroButton_IsDirty()
                        if ($macroResult -lt 0 -and $macroResult -ne -2) {
                            throw "VBVMR_MacroButton_IsDirty failed with code $macroResult"
                        }
                        if ($macroResult -gt 0) { $macroButtonsChanged = $true }
                    }

                    Send-Response @{ id = $id; ok = $true }
                }

                'parameters_dirty' {
                    Send-Response @{ id = $id; ok = $true; dirty = $parametersChanged }
                    $parametersChanged = $false
                }

                'macro_dirty' {
                    Send-Response @{ id = $id; ok = $true; dirty = $macroButtonsChanged }
                    $macroButtonsChanged = $false
                }

                'macro_get' {
                    $value = [single]0
                    $result = [VoicemeeterRemote]::VBVMR_MacroButton_GetStatus(
                        [int]$request.button, [ref]$value, 64
                    )
                    if ($result -lt 0) { throw "VBVMR_MacroButton_GetStatus failed with code $result" }
                    Send-Response @{ id = $id; ok = $true; value = $value }
                }

                'macro_set' {
                    $result = [VoicemeeterRemote]::VBVMR_MacroButton_SetStatus(
                        [int]$request.button, [single]$request.value, 64
                    )
                    if ($result -lt 0) { throw "VBVMR_MacroButton_SetStatus failed with code $result" }
                    Send-Response @{ id = $id; ok = $true }
                }

                'input_devices' {
                    $count = [VoicemeeterRemote]::VBVMR_Input_GetDeviceNumber()
                    if ($count -lt 0) { throw "VBVMR_Input_GetDeviceNumber failed with code $count" }
                    $devices = @()
                    for ($index = 0; $index -lt $count; $index++) {
                        $deviceType = 0
                        $name = New-Object System.Text.StringBuilder 512
                        $hardwareId = New-Object System.Text.StringBuilder 512
                        $result = [VoicemeeterRemote]::VBVMR_Input_GetDeviceDescA(
                            $index, [ref]$deviceType, $name, $hardwareId
                        )
                        if ($result -lt 0) { throw "VBVMR_Input_GetDeviceDescA failed with code $result" }
                        $devices += @{ index = $index; type = $deviceType; name = $name.ToString(); hardware_id = $hardwareId.ToString() }
                    }
                    Send-Response @{ id = $id; ok = $true; devices = @($devices) }
                }

                'output_devices' {
                    $count = [VoicemeeterRemote]::VBVMR_Output_GetDeviceNumber()
                    if ($count -lt 0) { throw "VBVMR_Output_GetDeviceNumber failed with code $count" }
                    $devices = @()
                    for ($index = 0; $index -lt $count; $index++) {
                        $deviceType = 0
                        $name = New-Object System.Text.StringBuilder 512
                        $hardwareId = New-Object System.Text.StringBuilder 512
                        $result = [VoicemeeterRemote]::VBVMR_Output_GetDeviceDescA(
                            $index, [ref]$deviceType, $name, $hardwareId
                        )
                        if ($result -lt 0) { throw "VBVMR_Output_GetDeviceDescA failed with code $result" }
                        $devices += @{ index = $index; type = $deviceType; name = $name.ToString(); hardware_id = $hardwareId.ToString() }
                    }
                    Send-Response @{ id = $id; ok = $true; devices = @($devices) }
                }

                'level' {
                    $value = [single]0
                    $result = [VoicemeeterRemote]::VBVMR_GetLevel(
                        [int]$request.type, [int]$request.channel, [ref]$value
                    )
                    if ($result -lt 0) { throw "VBVMR_GetLevel failed with code $result" }
                    Send-Response @{ id = $id; ok = $true; value = $value }
                }

                'logout' {
                    $result = [VoicemeeterRemote]::VBVMR_Logout()
                    $loggedIn = $false
                    Send-Response @{ id = $id; ok = ($result -eq 0); code = $result }
                    $stop = $true
                }

                default {
                    throw "Unknown operation: $($request.op)"
                }
            }
        }
        catch {
            Send-Response @{ id = $id; ok = $false; error = $_.Exception.Message }
        }
    }
}
catch {
    Send-Response @{ id = 'ready'; ok = $false; error = $_.Exception.Message }
    exit 1
}
finally {
    if ($loggedIn) {
        [void][VoicemeeterRemote]::VBVMR_Logout()
    }
}
