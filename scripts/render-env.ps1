#requires -Version 5.1
<#
.SYNOPSIS
    Gera os valores de ambiente corretos para o deploy no Render.

.DESCRIPTION
    Busca a connection string pooled do banco sei_monitor (owner sei_monitor_owner)
    no Neon, gera uma API key forte e grava tudo em .render.env.local.
    O arquivo é ignorado pelo git. Copie os valores para o painel do Render.
#>
param(
    [string]$Branch = 'production',
    [string]$Database = 'sei_monitor',
    [string]$Role = 'sei_monitor_owner',
    [string]$OutFile = '.render.env.local'
)

$ErrorActionPreference = 'Stop'

$saida = neon connection-string $Branch --database-name $Database --role-name $Role --pooled --color false 2>&1 | Out-String
$url = ($saida -split "`r?`n" | Where-Object { $_ -match '^postgres(ql)?://' } | Select-Object -First 1)

if ([string]::IsNullOrWhiteSpace($url)) {
    throw "Não foi possível obter a connection string de $Database/$Role no branch $Branch."
}

$bytes = New-Object byte[] 48
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$apiKey = [Convert]::ToBase64String($bytes)

$conteudo = @(
    '# Cole estes valores em Render > Environment. Não versione este arquivo.',
    'ASPNETCORE_ENVIRONMENT=Production',
    "DATABASE_URL=$($url.Trim())",
    "Seguranca__ApiKey=$apiKey",
    'AllowedHosts=*',
    'SeiMonitor__IntervalMinutes=30',
    'SeiMonitor__Http__TimeoutSeconds=90',
    'SeiMonitor__Http__ConnectTimeoutSeconds=20'
)

Set-Content -Path $OutFile -Value $conteudo -Encoding UTF8

Write-Host "Arquivo gerado: $OutFile" -ForegroundColor Green
Write-Host 'Variáveis para copiar no Render:' -ForegroundColor Cyan
Write-Host '  ASPNETCORE_ENVIRONMENT     Production'
Write-Host '  DATABASE_URL               URL pooled do Neon (banco sei_monitor, role sei_monitor_owner)'
Write-Host '  Seguranca__ApiKey          gerada agora, 64 caracteres'
Write-Host '  AllowedHosts               *'
Write-Host '  SeiMonitor__IntervalMinutes 30'
Write-Host '  SeiMonitor__Http__TimeoutSeconds 90'
Write-Host '  SeiMonitor__Http__ConnectTimeoutSeconds 20'
Write-Host ''
Write-Host 'Remova do Render: POSTGRES_*, APP_PORT, SEGURANCA_API_KEY, ALLOWED_HOSTS e SEI_MONITOR_INTERVAL_MINUTES.' -ForegroundColor Yellow
