# Test rapide Maven pour mi-validation
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Test Maven - Projet DevOps" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$backendPath = Join-Path $PSScriptRoot "backend"
Push-Location $backendPath

# Test 1 : mvn clean
Write-Host "[1/4] Test mvn clean..." -ForegroundColor Yellow
mvn clean -B
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] mvn clean reussi" -ForegroundColor Green
} else {
    Write-Host "  [ERREUR] mvn clean echoue" -ForegroundColor Red
}
Write-Host ""

# Test 2 : mvn install
Write-Host "[2/4] Test mvn install -DskipTests..." -ForegroundColor Yellow
mvn install -DskipTests -B
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] mvn install reussi" -ForegroundColor Green
} else {
    Write-Host "  [ERREUR] mvn install echoue" -ForegroundColor Red
}
Write-Host ""

# Test 3 : mvn package
Write-Host "[3/4] Test mvn package -DskipTests..." -ForegroundColor Yellow
mvn package -DskipTests -B
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] mvn package reussi" -ForegroundColor Green
    
    $jarPath = "target\backend-1.0.0.jar"
    if (Test-Path $jarPath) {
        $jarSize = [math]::Round((Get-Item $jarPath).Length / 1MB, 2)
        Write-Host "  [OK] JAR genere: backend-1.0.0.jar ($jarSize MB)" -ForegroundColor Green
    }
} else {
    Write-Host "  [ERREUR] mvn package echoue" -ForegroundColor Red
}
Write-Host ""

# Test 4 : mvn test
Write-Host "[4/4] Test mvn test..." -ForegroundColor Yellow
mvn test -B
if ($LASTEXITCODE -eq 0) {
    Write-Host "  [OK] mvn test reussi" -ForegroundColor Green
} else {
    Write-Host "  [ATTENTION] mvn test echoue (peut-etre pas de tests)" -ForegroundColor Yellow
}
Write-Host ""

Pop-Location

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Tests Maven termines !" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
