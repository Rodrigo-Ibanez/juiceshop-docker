param(
    [string]$Container = "juice-shop-nginx-edge-fase3",
    [string]$Since = "24h"
)

$ErrorActionPreference = "Stop"

Write-Host "`n=== DETECCAO DE ATAQUES - FASE 3 ETAPA 7 ===" -ForegroundColor Cyan

$logs = @(docker logs --timestamps --since $Since $Container 2>&1)
$dockerExit = $LASTEXITCODE

if ($dockerExit -ne 0) {
    throw "Falha ao consultar os logs do container: $Container"
}

$rules = @(
    [pscustomobject]@{
        Name = "Exposed Metrics"
        Method = "GET"
        Pattern = '^/metrics(?:\?.*)?$'
    },
    [pscustomobject]@{
        Name = "Possivel XXE - File Upload"
        Method = "POST"
        Pattern = '^/file-upload(?:\?.*)?$'
    },
    [pscustomobject]@{
        Name = "Possivel abuso - B2B Orders (RCE DoS)"
        Method = "POST"
        Pattern = '^/b2b/v2/orders(?:\?.*)?$'
    }
)

$detections = [System.Collections.Generic.List[object]]::new()

foreach ($line in $logs) {
    $logText = [string]$line

    if ($logText -match '\bmethod=(?<method>[A-Z]+)\s+uri="(?<uri>[^"]+)"') {
        $method = $Matches["method"]
        $uri = $Matches["uri"]

        foreach ($rule in $rules) {
            if (($method -eq $rule.Method) -and ($uri -match $rule.Pattern)) {
                $status = "N/D"

                if ($logText -match '\bstatus=(?<status>\d{3})') {
                    $status = $Matches["status"]
                }

                $detections.Add([pscustomobject]@{
                    Deteccao = $rule.Name
                    Metodo = $method
                    URI = $uri
                    Status = $status
                })
            }
        }
    }
}

Write-Host "`n=== EVENTOS IDENTIFICADOS ===" -ForegroundColor Cyan

if ($detections.Count -gt 0) {
    $detections | Format-Table -AutoSize -Wrap
}
else {
    Write-Host "Nenhum evento correspondente encontrado." -ForegroundColor Yellow
}

Write-Host "`n=== COBERTURA DAS REGRAS ===" -ForegroundColor Cyan

$found = 0

foreach ($rule in $rules) {
    $count = @(
        $detections | Where-Object { $_.Deteccao -eq $rule.Name }
    ).Count

    if ($count -gt 0) {
        $found++
        Write-Host "[DETECTADO] $($rule.Name): $count evento(s)" -ForegroundColor Green
    }
    else {
        Write-Host "[NAO DETECTADO] $($rule.Name)" -ForegroundColor Red
    }
}

Write-Host "`nRegras identificadas: $found de $($rules.Count)"
Write-Host "Marcadores X-Pentest-ID: nao utilizados como criterio."

if ($found -ne $rules.Count) {
    exit 2
}

exit 0
