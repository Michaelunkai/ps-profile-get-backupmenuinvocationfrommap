$__extractedFunctionName = 'Get-BackupMenuInvocationFromMap'
$__extractedCommandName = 'Get-BackupMenuInvocationFromMap'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Get-BackupMenuInvocationFromMap {
    param([Parameter(Mandatory)][string]$Path)

    $mapPath = Get-BackupMenuInvocationMapPath
    if (-not (Test-Path -LiteralPath $mapPath -PathType Leaf)) {
        return $null
    }

    $targetComparablePath = Get-BackupComparablePath -Path $Path
    $lines = @(Get-Content -LiteralPath $mapPath -ErrorAction SilentlyContinue)
    for ($i = $lines.Count - 1; $i -ge 0; $i--) {
        $parts = $lines[$i] -split "`t", 6
        if ($parts.Count -lt 5) {
            continue
        }

        if ((Get-BackupComparablePath -Path $parts[0]) -ne $targetComparablePath) {
            continue
        }

        $schemaVersion = 1
        if ($parts.Count -ge 6) {
            $parsedSchemaVersion = 0
            if ([int]::TryParse($parts[5], [ref]$parsedSchemaVersion) -and $parsedSchemaVersion -ge 1) {
                $schemaVersion = $parsedSchemaVersion
            }
        }

        return [pscustomobject]@{
            Path = $parts[0]
            FunctionName = $parts[1]
            Layer = [int]$parts[2]
            LegacySharedRepo = [System.Convert]::ToBoolean($parts[3])
            Timestamp = $parts[4]
            SchemaVersion = $schemaVersion
            Source = 'map'
        }
    }

    return $null
}

& $__extractedCommandName @__extractedArgs