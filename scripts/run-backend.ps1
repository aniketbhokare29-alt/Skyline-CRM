<#
    Starts the Skyline CRM JSON API on http://localhost:8080/api

    The backend is a plain Java HttpServer, so the only build tool involved is
    Maven for compiling and launching. It is always started from the repository
    root so Maven and the project configuration resolve consistently.
#>

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

$maven = (Get-Command mvn -ErrorAction SilentlyContinue).Source
if (-not $maven) {
    foreach ($candidate in @("C:\apache-maven-3.9.16\bin\mvn.cmd", "$env:MAVEN_HOME\bin\mvn.cmd")) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { $maven = $candidate; break }
    }
}
if (-not $maven) {
    throw "Maven was not found. Install Maven or add it to PATH."
}

$mavenRepo = Join-Path $root ".m2"
$sharedRepo = Join-Path (Split-Path -Parent $root) ".tools\m2"
if (Test-Path -LiteralPath $sharedRepo) { $mavenRepo = $sharedRepo }

$configuredDbUrl = if ([string]::IsNullOrWhiteSpace($env:CRM_DB_URL)) { "" } else { $env:CRM_DB_URL.Trim() }
if (-not $configuredDbUrl.StartsWith("jdbc:mysql:", [StringComparison]::OrdinalIgnoreCase)) {
    if (-not [string]::IsNullOrWhiteSpace($configuredDbUrl)) {
        Write-Host "Ignoring non-MySQL CRM_DB_URL; this launcher is configured for MySQL." -ForegroundColor Yellow
    }
    $env:CRM_DB_URL = "jdbc:mysql://localhost:3307/skyline_crm?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
    $configuredDbUrl = $env:CRM_DB_URL
    Write-Host "Using MySQL at localhost:3307. Set CRM_DB_URL to another MySQL instance." -ForegroundColor Cyan
} else {
    $env:CRM_DB_URL = $configuredDbUrl
}
$dbTarget = $configuredDbUrl -replace '^jdbc:mysql://', ''
$dbTarget = $dbTarget -replace '\?.*$', ''

if ($configuredDbUrl -like "jdbc:mysql:*") {
    if ([string]::IsNullOrWhiteSpace($env:CRM_DB_PASSWORD)) {
        $securePassword = Read-Host "Enter MySQL password for root" -AsSecureString
        $passwordPtr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
        try {
            $env:CRM_DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPtr)
        } finally {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPtr)
        }
    }
}

Write-Host ""
Write-Host "  Skyline CRM - JSON API" -ForegroundColor Cyan
Write-Host "  http://localhost:8080/api" -ForegroundColor DarkCyan
Write-Host "  database: $dbTarget" -ForegroundColor DarkGray
Write-Host ""

& $maven "-Dmaven.repo.local=$mavenRepo" -f "$root\backend\pom.xml" clean compile exec:java
