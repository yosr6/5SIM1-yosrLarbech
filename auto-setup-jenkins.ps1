# ============================================================
# Script d'Automatisation Complète Jenkins
# Configure automatiquement Jenkins pour le projet DevOps
# ============================================================

param(
    [string]$DockerHubUsername = "",
    [string]$DockerHubPassword = "",
    [string]$SonarToken = ""
)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " CONFIGURATION AUTOMATIQUE JENKINS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = $PSScriptRoot
$jenkinsUrl = "http://localhost:8080"

# ============================================================
# 1. Vérifier Jenkins
# ============================================================
Write-Host "[1/8] Vérification de Jenkins..." -ForegroundColor Yellow

try {
    $response = Invoke-WebRequest -Uri $jenkinsUrl -Method Get -TimeoutSec 5 -ErrorAction Stop
    Write-Host "  [OK] Jenkins accessible sur $jenkinsUrl" -ForegroundColor Green
} catch {
    Write-Host "  [ERREUR] Jenkins non accessible sur $jenkinsUrl" -ForegroundColor Red
    Write-Host "  Assurez-vous que Jenkins est démarré" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# ============================================================
# 2. Collecter les informations nécessaires
# ============================================================
Write-Host "[2/8] Collection des informations..." -ForegroundColor Yellow

if ([string]::IsNullOrEmpty($DockerHubUsername)) {
    Write-Host ""
    $DockerHubUsername = Read-Host "Entrez votre username Docker Hub"
}

if ([string]::IsNullOrEmpty($DockerHubPassword)) {
    $securePassword = Read-Host "Entrez votre password Docker Hub" -AsSecureString
    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    $DockerHubPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)
}

Write-Host ""
Write-Host "  Username Docker Hub : $DockerHubUsername" -ForegroundColor Green
Write-Host "  Password Docker Hub : ********" -ForegroundColor Green
Write-Host ""

# ============================================================
# 3. Démarrer SonarQube
# ============================================================
Write-Host "[3/8] Démarrage de SonarQube..." -ForegroundColor Yellow

$sonarRunning = $false
try {
    $sonarCheck = Invoke-WebRequest -Uri "http://localhost:9000" -Method Head -TimeoutSec 2 -ErrorAction SilentlyContinue
    $sonarRunning = $true
    Write-Host "  [OK] SonarQube déjà en cours d'exécution" -ForegroundColor Green
} catch {
    Write-Host "  [INFO] Démarrage de SonarQube avec Docker Compose..." -ForegroundColor Yellow
    
    Push-Location $projectRoot
    docker-compose up -d sonarqube
    Pop-Location
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] SonarQube démarré" -ForegroundColor Green
        Write-Host "  [INFO] Attente du démarrage complet (60 secondes)..." -ForegroundColor Yellow
        Start-Sleep -Seconds 60
        $sonarRunning = $true
    } else {
        Write-Host "  [ATTENTION] Échec du démarrage de SonarQube" -ForegroundColor Yellow
    }
}

Write-Host ""

# ============================================================
# 4. Générer le token SonarQube
# ============================================================
Write-Host "[4/8] Configuration SonarQube..." -ForegroundColor Yellow

if ($sonarRunning -and [string]::IsNullOrEmpty($SonarToken)) {
    Write-Host ""
    Write-Host "  Pour générer le token SonarQube :" -ForegroundColor Cyan
    Write-Host "  1. Ouvrez http://localhost:9000 dans votre navigateur" -ForegroundColor Gray
    Write-Host "  2. Login : admin / Password : admin" -ForegroundColor Gray
    Write-Host "  3. Changez le mot de passe si c'est la première fois" -ForegroundColor Gray
    Write-Host "  4. My Account → Security → Generate Token" -ForegroundColor Gray
    Write-Host "  5. Name : jenkins | Type : Global Analysis Token" -ForegroundColor Gray
    Write-Host "  6. Copiez le token généré" -ForegroundColor Gray
    Write-Host ""
    
    Start-Process "http://localhost:9000"
    Write-Host ""
    $SonarToken = Read-Host "Collez le token SonarQube ici"
    
    if (![string]::IsNullOrEmpty($SonarToken)) {
        Write-Host "  [OK] Token SonarQube récupéré" -ForegroundColor Green
    }
}

Write-Host ""

# ============================================================
# 5. Mettre à jour le Jenkinsfile avec le bon username
# ============================================================
Write-Host "[5/8] Mise à jour du Jenkinsfile..." -ForegroundColor Yellow

$jenkinsfilePath = Join-Path $projectRoot "Jenkinsfile"
$jenkinsfileContent = Get-Content $jenkinsfilePath -Raw

$needsUpdate = $false

if ($jenkinsfileContent -match "DOCKER_HUB_USER\s*=\s*'yosrlarbech'" -and $DockerHubUsername -ne "yosrlarbech") {
    $jenkinsfileContent = $jenkinsfileContent -replace "DOCKER_HUB_USER\s*=\s*'yosrlarbech'", "DOCKER_HUB_USER      = '$DockerHubUsername'"
    $needsUpdate = $true
    Write-Host "  [OK] Username Docker Hub mis à jour : $DockerHubUsername" -ForegroundColor Green
}

if ($jenkinsfileContent -match "DOCKER_IMAGE\s*=\s*'yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets'") {
    $newImageName = "$DockerHubUsername/${DockerHubUsername}-5sim1-appgestiondesprojets"
    $jenkinsfileContent = $jenkinsfileContent -replace "DOCKER_IMAGE\s*=\s*'yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets'", "DOCKER_IMAGE         = '$newImageName'"
    $needsUpdate = $true
    Write-Host "  [OK] Nom de l'image Docker mis à jour : $newImageName" -ForegroundColor Green
}

if ($needsUpdate) {
    Set-Content -Path $jenkinsfilePath -Value $jenkinsfileContent -NoNewline
    
    # Commit et push
    Push-Location $projectRoot
    git add Jenkinsfile
    git commit -m "chore: update Docker Hub username to $DockerHubUsername"
    
    Write-Host "  [INFO] Push des modifications vers GitHub..." -ForegroundColor Yellow
    git push
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Jenkinsfile mis à jour et poussé sur GitHub" -ForegroundColor Green
    }
    Pop-Location
} else {
    Write-Host "  [INFO] Jenkinsfile déjà configuré correctement" -ForegroundColor Green
}

Write-Host ""

# ============================================================
# 6. Créer le fichier de configuration XML du pipeline
# ============================================================
Write-Host "[6/8] Génération de la configuration Jenkins..." -ForegroundColor Yellow

$pipelineXml = @"
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job@1400.v7fd111b_ec82f">
  <description>Pipeline CI/CD - Mi-Validation DevOps - Application Gestion des Projets</description>
  <keepDependencies>false</keepDependencies>
  <properties>
    <com.coravy.hudson.plugins.github.GithubProjectProperty plugin="github@1.37.3.1">
      <projectUrl>https://github.com/yosr6/5SIM1-yosrLarbech/</projectUrl>
      <displayName></displayName>
    </com.coravy.hudson.plugins.github.GithubProjectProperty>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition" plugin="workflow-cps@3761.v48e9fa_98fbfa_">
    <scm class="hudson.plugins.git.GitSCM" plugin="git@5.2.1">
      <configVersion>2</configVersion>
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>https://github.com/yosr6/5SIM1-yosrLarbech.git</url>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>*/main</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
      <doGenerateSubmoduleConfigurations>false</doGenerateSubmoduleConfigurations>
      <submoduleCfg class="empty-list"/>
      <extensions/>
    </scm>
    <scriptPath>Jenkinsfile</scriptPath>
    <lightweight>true</lightweight>
  </definition>
  <triggers>
    <com.cloudbees.jenkins.GitHubPushTrigger plugin="github@1.37.3.1">
      <spec></spec>
    </com.cloudbees.jenkins.GitHubPushTrigger>
  </triggers>
  <disabled>false</disabled>
</flow-definition>
"@

$configPath = Join-Path $projectRoot "jenkins-pipeline-config.xml"
Set-Content -Path $configPath -Value $pipelineXml -Encoding UTF8
Write-Host "  [OK] Configuration pipeline générée : jenkins-pipeline-config.xml" -ForegroundColor Green

Write-Host ""

# ============================================================
# 7. Créer le script de configuration des credentials
# ============================================================
Write-Host "[7/8] Génération du script de credentials..." -ForegroundColor Yellow

$credentialsScript = @"
# Script de configuration des credentials Jenkins
# À exécuter dans la console Groovy de Jenkins (Manage Jenkins → Script Console)

import jenkins.model.Jenkins
import com.cloudbees.plugins.credentials.CredentialsProvider
import com.cloudbees.plugins.credentials.domains.Domain
import com.cloudbees.plugins.credentials.impl.UsernamePasswordCredentialsImpl
import com.cloudbees.plugins.credentials.CredentialsScope
import org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl

def jenkins = Jenkins.instance
def domain = Domain.global()
def store = jenkins.getExtensionList('com.cloudbees.plugins.credentials.SystemCredentialsProvider')[0].getStore()

// Credential Docker Hub
def dockerCredentials = new UsernamePasswordCredentialsImpl(
    CredentialsScope.GLOBAL,
    "docker-hub-credentials",
    "Docker Hub Credentials",
    "$DockerHubUsername",
    "$DockerHubPassword"
)

// Credential SonarQube
def sonarCredentials = new StringCredentialsImpl(
    CredentialsScope.GLOBAL,
    "sonar-token",
    "SonarQube Token",
    hudson.util.Secret.fromString("$SonarToken")
)

// Ajouter les credentials
store.addCredentials(domain, dockerCredentials)
store.addCredentials(domain, sonarCredentials)

println("✅ Credentials ajoutés avec succès !")
println("  - docker-hub-credentials : $DockerHubUsername")
println("  - sonar-token : configuré")
"@

$credentialsScriptPath = Join-Path $projectRoot "jenkins-credentials.groovy"
Set-Content -Path $credentialsScriptPath -Value $credentialsScript -Encoding UTF8
Write-Host "  [OK] Script credentials généré : jenkins-credentials.groovy" -ForegroundColor Green

Write-Host ""

# ============================================================
# 8. Instructions finales
# ============================================================
Write-Host "[8/8] Configuration terminée !" -ForegroundColor Green
Write-Host ""

Write-Host "========================================" -ForegroundColor Green
Write-Host " PROCHAINES ÉTAPES MANUELLES" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "ÉTAPE 1 : Configurer les Credentials dans Jenkins" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Option A - Via l'interface Jenkins (RECOMMANDÉ) :" -ForegroundColor Cyan
Write-Host "  1. Ouvrez : $jenkinsUrl/manage" -ForegroundColor Gray
Write-Host "  2. Cliquez : 'Manage Credentials'" -ForegroundColor Gray
Write-Host "  3. Cliquez : '(global)' domain" -ForegroundColor Gray
Write-Host "  4. Cliquez : 'Add Credentials'" -ForegroundColor Gray
Write-Host ""
Write-Host "     CREDENTIAL 1 - Docker Hub :" -ForegroundColor White
Write-Host "       - Kind : Username with password" -ForegroundColor Gray
Write-Host "       - Username : $DockerHubUsername" -ForegroundColor Gray
Write-Host "       - Password : [votre password Docker Hub]" -ForegroundColor Gray
Write-Host "       - ID : docker-hub-credentials" -ForegroundColor Cyan
Write-Host "       - Description : Docker Hub Credentials" -ForegroundColor Gray
Write-Host ""
Write-Host "     CREDENTIAL 2 - SonarQube :" -ForegroundColor White
Write-Host "       - Kind : Secret text" -ForegroundColor Gray
Write-Host "       - Secret : [token SonarQube]" -ForegroundColor Gray
Write-Host "       - ID : sonar-token" -ForegroundColor Cyan
Write-Host "       - Description : SonarQube Token" -ForegroundColor Gray
Write-Host ""
Write-Host "  Option B - Via Script Console (AVANCÉ) :" -ForegroundColor Cyan
Write-Host "  1. Ouvrez : $jenkinsUrl/script" -ForegroundColor Gray
Write-Host "  2. Copiez le contenu de : jenkins-credentials.groovy" -ForegroundColor Gray
Write-Host "  3. Collez dans la console et exécutez" -ForegroundColor Gray
Write-Host ""

Write-Host "ÉTAPE 2 : Créer le Pipeline Jenkins" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Option A - Via l'interface Jenkins (RECOMMANDÉ) :" -ForegroundColor Cyan
Write-Host "  1. Ouvrez : $jenkinsUrl" -ForegroundColor Gray
Write-Host "  2. Cliquez : 'New Item'" -ForegroundColor Gray
Write-Host "  3. Nom : DevOps-AppGestionDesProjets-Pipeline" -ForegroundColor Cyan
Write-Host "  4. Type : Pipeline" -ForegroundColor Gray
Write-Host "  5. OK" -ForegroundColor Gray
Write-Host ""
Write-Host "  Configuration :" -ForegroundColor White
Write-Host "    - Description : Pipeline CI/CD - Mi-Validation DevOps" -ForegroundColor Gray
Write-Host "    - Build Triggers : GitHub hook trigger (optionnel)" -ForegroundColor Gray
Write-Host "    - Pipeline Definition : Pipeline script from SCM" -ForegroundColor Gray
Write-Host "    - SCM : Git" -ForegroundColor Gray
Write-Host "    - Repository URL : https://github.com/yosr6/5SIM1-yosrLarbech.git" -ForegroundColor Gray
Write-Host "    - Branch : */main" -ForegroundColor Gray
Write-Host "    - Script Path : Jenkinsfile" -ForegroundColor Gray
Write-Host "    - Save" -ForegroundColor Gray
Write-Host ""
Write-Host "  Option B - Via Jenkins CLI (AVANCÉ) :" -ForegroundColor Cyan
Write-Host "    java -jar jenkins-cli.jar -s $jenkinsUrl create-job DevOps-AppGestionDesProjets-Pipeline < jenkins-pipeline-config.xml" -ForegroundColor Gray
Write-Host ""

Write-Host "ÉTAPE 3 : Lancer le Build" -ForegroundColor Yellow
Write-Host ""
Write-Host "  1. Allez dans le pipeline : DevOps-AppGestionDesProjets-Pipeline" -ForegroundColor Gray
Write-Host "  2. Cliquez : 'Build Now'" -ForegroundColor Gray
Write-Host "  3. Observez les 7 étapes du pipeline" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " FICHIERS GÉNÉRÉS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  jenkins-pipeline-config.xml    Configuration du pipeline" -ForegroundColor Gray
Write-Host "  jenkins-credentials.groovy     Script de configuration credentials" -ForegroundColor Gray
Write-Host "  Jenkinsfile                    Mis à jour avec votre username" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " INFORMATIONS IMPORTANTES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Jenkins URL       : $jenkinsUrl" -ForegroundColor Gray
Write-Host "  Repository GitHub : https://github.com/yosr6/5SIM1-yosrLarbech.git" -ForegroundColor Gray
Write-Host "  Docker Hub User   : $DockerHubUsername" -ForegroundColor Gray
Write-Host "  Docker Image      : $DockerHubUsername/${DockerHubUsername}-5sim1-appgestiondesprojets" -ForegroundColor Gray
Write-Host "  SonarQube URL     : http://localhost:9000" -ForegroundColor Gray
Write-Host ""

Write-Host "Pour plus de détails, consultez : JENKINS_CONFIG_GUIDE.md" -ForegroundColor Yellow
Write-Host ""
