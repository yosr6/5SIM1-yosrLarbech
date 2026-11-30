# ============================================================
# Script de Test Local - Projet DevOps
# Vérifie que tout est prêt pour la mi-validation Jenkins
# ============================================================

Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "   TEST LOCAL - Projet DevOps Mi-Validation" -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host ""

$ErrorActionPreference = "Continue"
$projectRoot = $PSScriptRoot
$backendPath = Join-Path $projectRoot "backend"

# ============================================================
# 1. Vérifications Prérequis
# ============================================================
Write-Host "[1/7] Vérification des prérequis..." -ForegroundColor Yellow

## Java
Write-Host "  - Java JDK..." -NoNewline
try {
    $javaVersion = java -version 2>&1 | Select-Object -First 1
    if ($javaVersion -match "version `"(\d+)") {
        $version = $Matches[1]
        if ([int]$version -ge 17) {
            Write-Host " OK (version $version)" -ForegroundColor Green
        } else {
            Write-Host " ERREUR (version $version < 17)" -ForegroundColor Red
        }
    }
} catch {
    Write-Host " NON TROUVÉ" -ForegroundColor Red
}

## Maven
Write-Host "  - Maven..." -NoNewline
try {
    $mavenVersion = mvn -version 2>&1 | Select-Object -First 1
    if ($mavenVersion -match "Apache Maven") {
        Write-Host " OK" -ForegroundColor Green
    }
} catch {
    Write-Host " NON TROUVÉ" -ForegroundColor Red
}

## Docker
Write-Host "  - Docker..." -NoNewline
try {
    $dockerVersion = docker --version 2>&1
    if ($dockerVersion -match "Docker version") {
        Write-Host " OK" -ForegroundColor Green
    }
} catch {
    Write-Host " NON TROUVÉ" -ForegroundColor Red
}

## Git
Write-Host "  - Git..." -NoNewline
try {
    $gitVersion = git --version 2>&1
    if ($gitVersion -match "git version") {
        Write-Host " OK" -ForegroundColor Green
    }
} catch {
    Write-Host " NON TROUVÉ" -ForegroundColor Red
}

Write-Host ""

# ============================================================
# 2. Vérification Git Remote
# ============================================================
Write-Host "[2/7] Vérification Git Remote..." -ForegroundColor Yellow

$gitRemote = git remote -v 2>&1
if ($gitRemote -match "origin") {
    Write-Host "  ✓ Remote Git configuré" -ForegroundColor Green
    Write-Host "    $gitRemote" -ForegroundColor Gray
} else {
    Write-Host "  [!] Aucun remote Git configure !" -ForegroundColor Red
    Write-Host "    Action requise : git remote add origin URL_DU_REPO" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================
# 3. Test Maven Clean
# ============================================================
Write-Host "[3/7] Test Maven Clean..." -ForegroundColor Yellow

Push-Location $backendPath
Write-Host "  Exécution de 'mvn clean'..." -ForegroundColor Gray

$cleanOutput = mvn clean -B 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ mvn clean réussi" -ForegroundColor Green
} else {
    Write-Host "  ✗ mvn clean échoué" -ForegroundColor Red
    Write-Host "  Dernières lignes:" -ForegroundColor Gray
    $cleanOutput | Select-Object -Last 5 | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
}

Write-Host ""

# ============================================================
# 4. Test Maven Install
# ============================================================
Write-Host "[4/7] Test Maven Install..." -ForegroundColor Yellow
Write-Host "  Exécution de 'mvn install -DskipTests'..." -ForegroundColor Gray

$installOutput = mvn install -DskipTests -B 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ mvn install réussi" -ForegroundColor Green
} else {
    Write-Host "  ✗ mvn install échoué" -ForegroundColor Red
    Write-Host "  Dernières lignes:" -ForegroundColor Gray
    $installOutput | Select-Object -Last 5 | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
}

Write-Host ""

# ============================================================
# 5. Test Maven Package
# ============================================================
Write-Host "[5/7] Test Maven Package..." -ForegroundColor Yellow
Write-Host "  Exécution de 'mvn package -DskipTests'..." -ForegroundColor Gray

$packageOutput = mvn package -DskipTests -B 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ mvn package réussi" -ForegroundColor Green
    
    # Vérifier la présence du JAR
    $jarPath = Join-Path $backendPath "target\backend-1.0.0.jar"
    if (Test-Path $jarPath) {
        $jarSize = (Get-Item $jarPath).Length / 1MB
        $jarSizeRounded = [math]::Round($jarSize, 2)
        Write-Host "  [OK] JAR genere : backend-1.0.0.jar ($jarSizeRounded MB)" -ForegroundColor Green
    }
} else {
    Write-Host "  ✗ mvn package échoué" -ForegroundColor Red
    Write-Host "  Dernières lignes:" -ForegroundColor Gray
    $packageOutput | Select-Object -Last 5 | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
}

Write-Host ""

# ============================================================
# 6. Test Maven Test
# ============================================================
Write-Host "[6/7] Test Maven Test..." -ForegroundColor Yellow
Write-Host "  Exécution de 'mvn test'..." -ForegroundColor Gray

$testOutput = mvn test -B 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ mvn test réussi" -ForegroundColor Green
    
    # Compter les tests
    $testResults = $testOutput | Select-String "Tests run:"
    if ($testResults) {
        Write-Host "  $($testResults[-1])" -ForegroundColor Gray
    }
} else {
    Write-Host "  ⚠ mvn test échoué (peut-être normal si pas de tests)" -ForegroundColor Yellow
    
    # Vérifier si c'est juste qu'il n'y a pas de tests
    if ($testOutput -match "No tests to run" -or $testOutput -match "There are no tests to run") {
        Write-Host "  ℹ Aucun test unitaire trouvé" -ForegroundColor Cyan
    }
}

Pop-Location
Write-Host ""

# ============================================================
# 7. Vérification Fichiers Importants
# ============================================================
Write-Host "[7/7] Vérification des fichiers importants..." -ForegroundColor Yellow

$requiredFiles = @(
    @{ Path = "Jenkinsfile"; Description = "Pipeline Jenkins" },
    @{ Path = "docker-compose.yml"; Description = "Docker Compose" },
    @{ Path = "backend\Dockerfile"; Description = "Dockerfile Backend" },
    @{ Path = "backend\pom.xml"; Description = "POM Maven" },
    @{ Path = "frontend\Dockerfile"; Description = "Dockerfile Frontend" },
    @{ Path = "monitoring\prometheus.yml"; Description = "Config Prometheus" }
)

foreach ($file in $requiredFiles) {
    $fullPath = Join-Path $projectRoot $file.Path
    if (Test-Path $fullPath) {
        Write-Host "  ✓ $($file.Description)" -ForegroundColor Green
    } else {
        Write-Host "  ✗ $($file.Description) MANQUANT" -ForegroundColor Red
    }
}

Write-Host ""

# ============================================================
# Résumé Final
# ============================================================
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host "   RÉSUMÉ" -ForegroundColor Cyan
Write-Host "======================================================" -ForegroundColor Cyan

Write-Host ""
Write-Host "Actions suivantes recommandées :" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Si Git Remote non configuré :" -ForegroundColor White
Write-Host "   git remote add origin https://github.com/USERNAME/REPO.git" -ForegroundColor Gray
Write-Host "   git push -u origin main" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Installer et configurer Jenkins" -ForegroundColor White
Write-Host "   - Ajouter credentials Docker Hub (ID: docker-hub-credentials)" -ForegroundColor Gray
Write-Host "   - Ajouter token SonarQube (ID: sonar-token)" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Créer le pipeline Jenkins" -ForegroundColor White
Write-Host "   - Type: Pipeline from SCM" -ForegroundColor Gray
Write-Host "   - Repository: votre repo Git" -ForegroundColor Gray
Write-Host "   - Script Path: Jenkinsfile" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Lancer le build Jenkins et vérifier les 5 étapes" -ForegroundColor White
Write-Host ""
Write-Host "Pour plus de détails, consultez :" -ForegroundColor Cyan
Write-Host "  - STATUS_PROJET.md" -ForegroundColor Gray
Write-Host "  - GUIDE_MI_VALIDATION.md" -ForegroundColor Gray
Write-Host ""
Write-Host "======================================================" -ForegroundColor Cyan
Write-Host ""
