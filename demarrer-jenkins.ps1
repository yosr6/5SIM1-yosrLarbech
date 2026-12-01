# ============================================================
# Script de Démarrage Automatique Jenkins
# ============================================================

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " DEMARRAGE JENKINS" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# 1. Vérifier si Jenkins est déjà en cours
Write-Host "[1/5] Verification si Jenkins est deja en cours..." -ForegroundColor Yellow

$ports = @(8080, 8081, 8082)
$jenkinsRunning = $false
$jenkinsPort = 0

foreach ($port in $ports) {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("localhost", $port)
        $tcp.Close()
        Write-Host "  [OK] Jenkins detecte sur port $port" -ForegroundColor Green
        $jenkinsRunning = $true
        $jenkinsPort = $port
        break
    } catch {
        # Port fermé
    }
}

if ($jenkinsRunning) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " JENKINS DEJA EN COURS !" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "URL : http://localhost:$jenkinsPort" -ForegroundColor Cyan
    Write-Host ""
    Start-Process "http://localhost:$jenkinsPort"
    Write-Host "Jenkins ouvert dans votre navigateur !" -ForegroundColor Green
    Write-Host ""
    Write-Host "Suivez maintenant : GUIDE_VISUEL_3_ETAPES.md" -ForegroundColor Yellow
    Write-Host ""
    exit 0
}

Write-Host "  [INFO] Jenkins non detecte en cours d'execution" -ForegroundColor Gray
Write-Host ""

# 2. Chercher le service Jenkins
Write-Host "[2/5] Recherche du service Windows Jenkins..." -ForegroundColor Yellow

$jenkinsService = Get-Service | Where-Object { $_.Name -like "*jenkins*" -or $_.DisplayName -like "*jenkins*" }

if ($jenkinsService) {
    Write-Host "  [OK] Service trouve : $($jenkinsService.DisplayName)" -ForegroundColor Green
    Write-Host "  Status : $($jenkinsService.Status)" -ForegroundColor Gray
    
    if ($jenkinsService.Status -eq "Running") {
        Write-Host "  [INFO] Le service est Running mais pas accessible" -ForegroundColor Yellow
        Write-Host "  Attendez quelques secondes..." -ForegroundColor Gray
        Start-Sleep -Seconds 10
    } else {
        Write-Host ""
        Write-Host "  Demarrage du service Jenkins..." -ForegroundColor Cyan
        Start-Service $jenkinsService.Name -ErrorAction SilentlyContinue
        
        if ($?) {
            Write-Host "  [OK] Service demarre !" -ForegroundColor Green
            Write-Host "  Attente du demarrage complet (30 secondes)..." -ForegroundColor Gray
            Start-Sleep -Seconds 30
            
            # Vérifier à nouveau
            foreach ($port in $ports) {
                try {
                    $tcp = New-Object System.Net.Sockets.TcpClient
                    $tcp.Connect("localhost", $port)
                    $tcp.Close()
                    Write-Host "  [OK] Jenkins accessible sur port $port" -ForegroundColor Green
                    Start-Process "http://localhost:$port"
                    Write-Host ""
                    Write-Host "Suivez : GUIDE_VISUEL_3_ETAPES.md" -ForegroundColor Yellow
                    Write-Host ""
                    exit 0
                } catch {}
            }
        } else {
            Write-Host "  [ERREUR] Impossible de demarrer le service" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  [INFO] Aucun service Jenkins trouve" -ForegroundColor Gray
}

Write-Host ""

# 3. Chercher Jenkins WAR
Write-Host "[3/5] Recherche de jenkins.war..." -ForegroundColor Yellow

$possiblePaths = @(
    "C:\Program Files\Jenkins",
    "C:\Program Files (x86)\Jenkins",
    "C:\Jenkins",
    "$env:USERPROFILE\jenkins",
    "$env:USERPROFILE\Downloads"
)

$jenkinsWar = $null

foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $warFile = Get-ChildItem -Path $path -Filter "jenkins.war" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($warFile) {
            $jenkinsWar = $warFile.FullName
            Write-Host "  [OK] jenkins.war trouve : $jenkinsWar" -ForegroundColor Green
            break
        }
    }
}

if ($jenkinsWar) {
    Write-Host ""
    Write-Host "  Demarrage de Jenkins depuis le WAR..." -ForegroundColor Cyan
    Write-Host "  Commande : java -jar $jenkinsWar --httpPort=8081" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  [INFO] Jenkins demarre en arriere-plan..." -ForegroundColor Yellow
    Write-Host "  Attendez 30-60 secondes..." -ForegroundColor Gray
    Write-Host ""
    
    Start-Process java -ArgumentList "-jar", $jenkinsWar, "--httpPort=8081" -WindowStyle Hidden
    Start-Sleep -Seconds 30
    
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("localhost", 8081)
        $tcp.Close()
        Write-Host "  [OK] Jenkins accessible sur http://localhost:8081" -ForegroundColor Green
        Start-Process "http://localhost:8081"
        Write-Host ""
        Write-Host "Suivez : GUIDE_VISUEL_3_ETAPES.md" -ForegroundColor Yellow
        Write-Host ""
        exit 0
    } catch {
        Write-Host "  [ATTENTION] Jenkins demarre... verifiez dans 1 minute" -ForegroundColor Yellow
        Write-Host "  URL : http://localhost:8081" -ForegroundColor Cyan
    }
} else {
    Write-Host "  [INFO] jenkins.war non trouve" -ForegroundColor Gray
}

Write-Host ""

# 4. Vérifier l'installation Jenkins
Write-Host "[4/5] Verification de l'installation Jenkins..." -ForegroundColor Yellow

$jenkinsInstalled = $false
$jenkinsPath = "C:\Program Files\Jenkins"

if (Test-Path $jenkinsPath) {
    Write-Host "  [OK] Jenkins installe dans : $jenkinsPath" -ForegroundColor Green
    $jenkinsInstalled = $true
} else {
    Write-Host "  [INFO] Jenkins non trouve dans les emplacements standards" -ForegroundColor Gray
}

Write-Host ""

# 5. Instructions
Write-Host "[5/5] Instructions" -ForegroundColor Yellow
Write-Host ""

if (!$jenkinsInstalled) {
    Write-Host "============================================" -ForegroundColor Red
    Write-Host " JENKINS NON INSTALLE" -ForegroundColor Red
    Write-Host "============================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Jenkins ne semble pas etre installe sur cette machine." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Options :" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Option 1 - Installer Jenkins (RECOMMANDE)" -ForegroundColor Green
    Write-Host "  1. Allez sur : https://www.jenkins.io/download/" -ForegroundColor Gray
    Write-Host "  2. Telechargez 'Windows' (fichier MSI)" -ForegroundColor Gray
    Write-Host "  3. Installez en choisissant le port 8081" -ForegroundColor Gray
    Write-Host "  4. Jenkins demarre automatiquement" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Option 2 - Jenkins dans Docker" -ForegroundColor Green
    Write-Host "  (Si Docker Desktop est installe et demarre)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  docker run -d -p 8081:8080 -p 50000:50000 \" -ForegroundColor Gray
    Write-Host "    -v jenkins_home:/var/jenkins_home \" -ForegroundColor Gray
    Write-Host "    --name jenkins jenkins/jenkins:lts" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Option 3 - Utiliser un Jenkins existant" -ForegroundColor Green
    Write-Host "  Si vous avez Jenkins sur une autre machine :" -ForegroundColor Gray
    Write-Host "  - Modifiez les fichiers de documentation" -ForegroundColor Gray
    Write-Host "  - Remplacez http://localhost:8081 par l'URL de votre Jenkins" -ForegroundColor Gray
    Write-Host ""
} else {
    Write-Host "============================================" -ForegroundColor Yellow
    Write-Host " JENKINS INSTALLE MAIS NON DEMARRE" -ForegroundColor Yellow
    Write-Host "============================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Essayez ces methodes :" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Methode 1 - Via Services Windows :" -ForegroundColor White
    Write-Host "  1. Appuyez sur Win + R" -ForegroundColor Gray
    Write-Host "  2. Tapez : services.msc" -ForegroundColor Gray
    Write-Host "  3. Cherchez 'Jenkins'" -ForegroundColor Gray
    Write-Host "  4. Clic droit → Demarrer" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Methode 2 - Via ligne de commande (Administrateur) :" -ForegroundColor White
    Write-Host "  net start jenkins" -ForegroundColor Gray
    Write-Host ""
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " DOCUMENTATION" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Consultez : DEMARRAGE_SERVICES.md" -ForegroundColor White
Write-Host "Pour plus de details sur le demarrage" -ForegroundColor Gray
Write-Host ""
