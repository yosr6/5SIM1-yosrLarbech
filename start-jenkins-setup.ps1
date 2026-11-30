# ============================================================
# Script de Démarrage Rapide - Configuration Jenkins
# Ouvre Jenkins et prépare SonarQube automatiquement
# ============================================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " DEMARRAGE CONFIGURATION JENKINS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = $PSScriptRoot

# ============================================================
# 1. Vérifier Jenkins
# ============================================================
Write-Host "[1/4] Vérification de Jenkins..." -ForegroundColor Yellow

$jenkinsUrl = "http://localhost:8080"
$jenkinsRunning = $false

try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect("localhost", 8080)
    $tcp.Close()
    $jenkinsRunning = $true
    Write-Host "  [OK] Jenkins accessible sur $jenkinsUrl" -ForegroundColor Green
} catch {
    Write-Host "  [ERREUR] Jenkins non accessible" -ForegroundColor Red
    Write-Host "  Assurez-vous que Jenkins est démarré" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# ============================================================
# 2. Démarrer SonarQube
# ============================================================
Write-Host "[2/4] Préparation de SonarQube..." -ForegroundColor Yellow

Push-Location $projectRoot

$sonarRunning = $false
try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect("localhost", 9000)
    $tcp.Close()
    $sonarRunning = $true
    Write-Host "  [OK] SonarQube déjà en cours d'exécution" -ForegroundColor Green
} catch {
    Write-Host "  [INFO] Démarrage de SonarQube..." -ForegroundColor Yellow
    docker-compose up -d sonarqube
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] SonarQube démarré (attente 60s pour le démarrage complet...)" -ForegroundColor Green
        $sonarRunning = $true
    } else {
        Write-Host "  [ERREUR] Échec du démarrage de SonarQube" -ForegroundColor Red
    }
}

Pop-Location
Write-Host ""

# ============================================================
# 3. Ouvrir les pages nécessaires
# ============================================================
Write-Host "[3/4] Ouverture des pages..." -ForegroundColor Yellow

Write-Host "  [INFO] Ouverture de Jenkins..." -ForegroundColor Gray
Start-Process $jenkinsUrl
Start-Sleep -Seconds 2

if ($sonarRunning) {
    Write-Host "  [INFO] Ouverture de SonarQube..." -ForegroundColor Gray
    Start-Process "http://localhost:9000"
    Start-Sleep -Seconds 1
}

Write-Host "  [INFO] Ouverture de Docker Hub..." -ForegroundColor Gray
Start-Process "https://hub.docker.com"
Start-Sleep -Seconds 1

Write-Host "  [INFO] Ouverture du guide..." -ForegroundColor Gray
$guidePath = Join-Path $projectRoot "ACTIONS_IMMEDIATES.md"
if (Test-Path $guidePath) {
    Start-Process $guidePath
}

Write-Host ""

# ============================================================
# 4. Afficher les instructions
# ============================================================
Write-Host "[4/4] Instructions" -ForegroundColor Green
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " FENETRES OUVERTES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Jenkins      : $jenkinsUrl" -ForegroundColor Gray
Write-Host "  SonarQube    : http://localhost:9000" -ForegroundColor Gray
Write-Host "  Docker Hub   : https://hub.docker.com" -ForegroundColor Gray
Write-Host "  Guide        : ACTIONS_IMMEDIATES.md" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " SUIVEZ CES 3 ETAPES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "ETAPE 1 : Ajouter les Credentials Jenkins" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Dans Jenkins :" -ForegroundColor White
Write-Host "  → Manage Jenkins → Manage Credentials → (global) → Add Credentials" -ForegroundColor Gray
Write-Host ""
Write-Host "  CREDENTIAL 1 - Docker Hub :" -ForegroundColor Cyan
Write-Host "    Kind : Username with password" -ForegroundColor Gray
Write-Host "    ID   : docker-hub-credentials" -ForegroundColor Green
Write-Host ""
Write-Host "  CREDENTIAL 2 - SonarQube :" -ForegroundColor Cyan
Write-Host "    Kind : Secret text" -ForegroundColor Gray
Write-Host "    ID   : sonar-token" -ForegroundColor Green
Write-Host ""
Write-Host "    Pour le token SonarQube :" -ForegroundColor Yellow
Write-Host "      → SonarQube (http://localhost:9000)" -ForegroundColor Gray
Write-Host "      → Login : admin / admin" -ForegroundColor Gray
Write-Host "      → My Account → Security → Generate Token" -ForegroundColor Gray
Write-Host "      → Name: jenkins | Type: Global Analysis Token" -ForegroundColor Gray
Write-Host ""

Write-Host "ETAPE 2 : Créer le Pipeline" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Dans Jenkins :" -ForegroundColor White
Write-Host "  → New Item" -ForegroundColor Gray
Write-Host "  → Nom : DevOps-AppGestionDesProjets-Pipeline" -ForegroundColor Green
Write-Host "  → Type : Pipeline" -ForegroundColor Gray
Write-Host ""
Write-Host "  Configuration :" -ForegroundColor White
Write-Host "    Definition   : Pipeline script from SCM" -ForegroundColor Gray
Write-Host "    SCM          : Git" -ForegroundColor Gray
Write-Host "    Repository   : https://github.com/yosr6/5SIM1-yosrLarbech.git" -ForegroundColor Green
Write-Host "    Branch       : */main" -ForegroundColor Gray
Write-Host "    Script Path  : Jenkinsfile" -ForegroundColor Gray
Write-Host ""

Write-Host "ETAPE 3 : Lancer le Build" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Dans le pipeline :" -ForegroundColor White
Write-Host "  → Build Now" -ForegroundColor Gray
Write-Host "  → Cliquez sur #1" -ForegroundColor Gray
Write-Host "  → Console Output" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Green
Write-Host " INFORMATIONS IMPORTANTES" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Repository GitHub : https://github.com/yosr6/5SIM1-yosrLarbech" -ForegroundColor Gray
Write-Host ""
Write-Host "  IDs des Credentials (NE PAS SE TROMPER !) :" -ForegroundColor Yellow
Write-Host "    1. docker-hub-credentials" -ForegroundColor Cyan
Write-Host "    2. sonar-token" -ForegroundColor Cyan
Write-Host ""
Write-Host "  SonarQube Login :" -ForegroundColor Yellow
Write-Host "    Username : admin" -ForegroundColor Gray
Write-Host "    Password : admin (changez au 1er login)" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " DOCUMENTATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Guide complet   : ACTIONS_IMMEDIATES.md" -ForegroundColor Gray
Write-Host "  Credentials     : JENKINS_CREDENTIALS_INFO.txt" -ForegroundColor Gray
Write-Host "  Configuration   : JENKINS_CONFIG_GUIDE.md" -ForegroundColor Gray
Write-Host ""

Write-Host "Temps estimé total : 15-20 minutes" -ForegroundColor Yellow
Write-Host ""
Write-Host "Bon courage ! Vous êtes presque au bout ! 🚀" -ForegroundColor Green
Write-Host ""
