$ErrorActionPreference = 'Stop'
$dllPath = $args[0]
$loggedIn = $false

function Send-Response($response) {
    [Console]::Out.WriteLine(($response | ConvertTo-Json -Compress -Depth 4))
    [Console]::Out.Flush()
}

function Get-EngineStatus {
    $dirty = [VoicemeeterRemote]::VBVMR_IsParametersDirty()
    if ($dirty -lt 0) {
        return @{ running = $false; type = 0 }
    }

    $type = 0
    $result = [VoicemeeterRemote]::VBVMR_GetVoicemeeterType([ref]$type)

    if ($result -ne 0) {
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
    public static extern int VBVMR_IsParametersDirty();

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern int VBVMR_GetVoicemeeterType(out int type);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_GetParameterFloat(string name, out float value);

    [DllImport("VoicemeeterRemote64.dll", CallingConvention = CallingConvention.StdCall, CharSet = CharSet.Ansi)]
    public static extern int VBVMR_SetParameterFloat(string name, float value);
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

                'get' {
                    $value = [single]0
                    $result = [VoicemeeterRemote]::VBVMR_GetParameterFloat(
                        [string]$request.parameter,
                        [ref]$value
                    )

                    if ($result -ne 0) {
                        throw "VBVMR_GetParameterFloat failed with code $result"
                    }

                    Send-Response @{ id = $id; ok = $true; value = $value }
                }

                'set' {
                    $result = [VoicemeeterRemote]::VBVMR_SetParameterFloat(
                        [string]$request.parameter,
                        [single]$request.value
                    )

                    if ($result -ne 0) {
                        throw "VBVMR_SetParameterFloat failed with code $result"
                    }

                    Send-Response @{ id = $id; ok = $true }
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
