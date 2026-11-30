# ============================================================
# Script pour Ouvrir Jenkins - Détection Automatique du Port
# ============================================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " OUVERTURE DE JENKINS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Liste des ports à vérifier
$ports = @(8081, 8080, 8082, 9090)
$jenkinsUrl = $null
$jenkinsPort = 0

Write-Host "Recherche de Jenkins..." -ForegroundColor Yellow
Write-Host ""

foreach ($port in $ports) {
    Write-Host "  Verification du port $port..." -NoNewline
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("localhost", $port)
        $tcp.Close()
        
        Write-Host " OUVERT" -ForegroundColor Green
        $jenkinsUrl = "http://localhost:$port"
        $jenkinsPort = $port
        break
    } catch {
        Write-Host " FERME" -ForegroundColor Gray
    }
}

Write-Host ""

if ($jenkinsUrl) {
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " JENKINS TROUVE !" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  URL : $jenkinsUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Ouverture de Jenkins dans le navigateur..." -ForegroundColor Yellow
    Start-Process $jenkinsUrl
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host " PROCHAINES ETAPES" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Dans Jenkins, suivez ces 3 etapes :" -ForegroundColor White
    Write-Host ""
    Write-Host "1. CREDENTIALS (5 min)" -ForegroundColor Yellow
    Write-Host "   Manage Jenkins → Manage Credentials → (global)" -ForegroundColor Gray
    Write-Host "   → Add Credentials" -ForegroundColor Gray
    Write-Host ""
    Write-Host "   Credential 1 - Docker Hub :" -ForegroundColor Cyan
    Write-Host "     Kind : Username with password" -ForegroundColor Gray
    Write-Host "     ID   : docker-hub-credentials" -ForegroundColor Green
    Write-Host ""
    Write-Host "   Credential 2 - SonarQube :" -ForegroundColor Cyan
    Write-Host "     Kind : Secret text" -ForegroundColor Gray
    Write-Host "     ID   : sonar-token" -ForegroundColor Green
    Write-Host ""
    Write-Host "2. CREER LE PIPELINE (5 min)" -ForegroundColor Yellow
    Write-Host "   New Item → DevOps-AppGestionDesProjets-Pipeline" -ForegroundColor Gray
    Write-Host "   Type : Pipeline" -ForegroundColor Gray
    Write-Host "   Definition : Pipeline script from SCM" -ForegroundColor Gray
    Write-Host "   SCM : Git" -ForegroundColor Gray
    Write-Host "   Repository : https://github.com/yosr6/5SIM1-yosrLarbech.git" -ForegroundColor Green
    Write-Host "   Branch : */main" -ForegroundColor Gray
    Write-Host "   Script Path : Jenkinsfile" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3. LANCER LE BUILD (5 min)" -ForegroundColor Yellow
    Write-Host "   Build Now → Cliquez sur #1 → Console Output" -ForegroundColor Gray
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host " DOCUMENTATION" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Guide detaille : ACTIONS_IMMEDIATES.md" -ForegroundColor Gray
    Write-Host "  Credentials    : JENKINS_CREDENTIALS_INFO.txt" -ForegroundColor Gray
    Write-Host ""
    
} else {
    Write-Host "========================================" -ForegroundColor Red
    Write-Host " JENKINS NON TROUVE" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Jenkins n'est pas accessible sur les ports courants." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Solutions :" -ForegroundColor Cyan
    Write-Host "  1. Demarrez Jenkins" -ForegroundColor Gray
    Write-Host "  2. Verifiez le port dans la configuration Jenkins" -ForegroundColor Gray
    Write-Host "  3. Si Jenkins est sur un autre port, ouvrez manuellement :" -ForegroundColor Gray
    Write-Host "     http://localhost:VOTRE_PORT" -ForegroundColor Gray
    Write-Host ""
}

Write-Host ""
