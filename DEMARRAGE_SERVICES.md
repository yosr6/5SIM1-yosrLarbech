# 🚀 DÉMARRAGE DES SERVICES - Guide Rapide

**Problème détecté** : Jenkins et Docker ne sont pas en cours d'exécution

---

## ⚠️ SITUATION ACTUELLE

- ❌ Jenkins non accessible sur http://localhost:8081
- ❌ SonarQube non accessible sur http://localhost:9000
- ❌ Docker Desktop non détecté

**Pas de panique ! Voici comment tout démarrer :**

---

## 📋 ÉTAPE 1 : DÉMARRER DOCKER DESKTOP (Si installé)

### Option A : Docker Desktop installé

1. **Cherchez "Docker Desktop"** dans le menu Démarrer de Windows
2. **Cliquez** sur l'application Docker Desktop
3. **Attendez** que Docker démarre (icône baleine dans la barre des tâches)
4. **Vérifiez** : L'icône de Docker doit être visible et animée
5. **Attendez** ~30-60 secondes que Docker soit complètement démarré

### Option B : Docker Desktop NON installé

**Téléchargez et installez Docker Desktop** :
1. Allez sur : https://www.docker.com/products/docker-desktop/
2. Téléchargez Docker Desktop pour Windows
3. Installez (double-cliquez sur le fichier téléchargé)
4. Redémarrez votre PC si demandé
5. Lancez Docker Desktop

---

## 📋 ÉTAPE 2 : DÉMARRER JENKINS

### Option A : Jenkins installé comme Service Windows

**Méthode 1 - Via Services Windows** :
1. Appuyez sur `Win + R`
2. Tapez : `services.msc`
3. Appuyez sur Entrée
4. Cherchez "Jenkins" dans la liste
5. Clic droit → **Démarrer**
6. Attendez 30 secondes
7. Ouvrez : http://localhost:8080 ou http://localhost:8081

**Méthode 2 - Via ligne de commande** :
```powershell
# Ouvrez PowerShell en Administrateur
net start jenkins
```

### Option B : Jenkins installé manuellement (WAR file)

**Si Jenkins est un fichier WAR** :
```powershell
# Allez dans le dossier où se trouve jenkins.war
cd C:\chemin\vers\jenkins

# Démarrez Jenkins
java -jar jenkins.war --httpPort=8081
```

### Option C : Jenkins dans Docker (Alternative)

**Si vous avez Docker Desktop démarré** :
```powershell
docker run -d -p 8081:8080 -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  --name jenkins jenkins/jenkins:lts

# Récupérez le mot de passe initial
Start-Sleep -Seconds 20
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

### Option D : Jenkins NON installé

**Téléchargez et installez Jenkins** :

**Méthode 1 - Windows Installer (RECOMMANDÉ)** :
1. Allez sur : https://www.jenkins.io/download/
2. Téléchargez "Windows" (fichier MSI)
3. Installez (double-cliquez)
4. Choisissez le port 8081 pendant l'installation
5. Jenkins démarre automatiquement

**Méthode 2 - WAR file** :
1. Téléchargez jenkins.war : https://www.jenkins.io/download/
2. Exécutez :
   ```powershell
   java -jar jenkins.war --httpPort=8081
   ```

---

## ✅ VÉRIFICATION

### Vérifier Docker

**Dans PowerShell** :
```powershell
docker --version
docker ps
```

**Résultat attendu** :
```
Docker version 24.x.x
CONTAINER ID   IMAGE     COMMAND   ...
```

### Vérifier Jenkins

**Ouvrez dans votre navigateur** :
- http://localhost:8080
- OU http://localhost:8081

**Résultat attendu** : Page Jenkins s'affiche

---

## 🔄 APRÈS DÉMARRAGE

### Une fois Docker et Jenkins démarrés :

**1. Démarrer SonarQube** :
```powershell
cd "c:\Users\MSI\Downloads\DevOps-AppGestionDesProjets-main\DevOps-AppGestionDesProjets-main"
docker compose up -d sonarqube
```

**2. Vérifier les services** :
```powershell
docker compose ps
```

**3. Accéder aux services** :
- Jenkins : http://localhost:8081
- SonarQube : http://localhost:9000 (attendre 60 secondes)

---

## 📋 ALTERNATIVE : CONFIGURATION SANS DOCKER

**Si Docker n'est pas disponible**, vous pouvez :

### Pour SonarQube :
1. Téléchargez SonarQube Community : https://www.sonarsource.com/products/sonarqube/downloads/
2. Décompressez
3. Exécutez : `bin/windows-x86-64/StartSonar.bat`
4. Accédez à : http://localhost:9000

### Pour l'application Spring Boot :
```powershell
cd backend
mvn spring-boot:run
```

**Mais Docker est FORTEMENT recommandé pour le projet complet !**

---

## 🚨 PROBLÈMES COURANTS

### Docker : "WSL 2 installation is incomplete"
**Solution** :
1. Installez WSL 2 : https://aka.ms/wsl2kernel
2. Redémarrez Docker Desktop

### Docker : "Hardware assisted virtualization"
**Solution** :
1. Activez la virtualisation dans le BIOS
2. Redémarrez le PC

### Jenkins : Port 8080 déjà utilisé
**Solution** :
Changez le port dans la configuration Jenkins ou utilisez 8081

### Jenkins : "Service not found"
**Solution** :
Jenkins n'est pas installé comme service, utilisez la méthode WAR

---

## 📞 RÉSUMÉ DES ACTIONS

### SI TOUT EST INSTALLÉ :

1. ✅ Démarrer Docker Desktop
2. ✅ Démarrer Jenkins (service ou WAR)
3. ✅ Attendre 30-60 secondes
4. ✅ Vérifier http://localhost:8081
5. ✅ Lancer `docker compose up -d sonarqube`
6. ✅ Continuer avec le GUIDE_VISUEL_3_ETAPES.md

### SI RIEN N'EST INSTALLÉ :

**Ordre d'installation recommandé** :

1. **Docker Desktop** (1er - car nécessaire pour SonarQube)
   - https://www.docker.com/products/docker-desktop/
   - Redémarrer le PC

2. **Jenkins** (2ème)
   - https://www.jenkins.io/download/
   - Installer avec le MSI Windows
   - Choisir port 8081

3. **Démarrer les services**
   - Docker Desktop
   - Jenkins (automatique après installation)

4. **Lancer SonarQube avec Docker**
   ```powershell
   docker compose up -d sonarqube
   ```

---

## ⏱️ TEMPS ESTIMÉ

- **Si déjà installé** : 2-3 minutes (juste démarrer)
- **Si installation nécessaire** : 30-45 minutes

---

## 🎯 PROCHAINES ÉTAPES

Une fois Jenkins et Docker démarrés :

1. ✅ Vérifiez : http://localhost:8081 (Jenkins)
2. ✅ Lancez SonarQube : `docker compose up -d sonarqube`
3. ✅ Suivez : **GUIDE_VISUEL_3_ETAPES.md**

---

## 📧 AIDE SUPPLÉMENTAIRE

**Vérifiez également** :
- START_HERE.md
- JENKINS_PORT_8081.md
- ACTIONS_IMMEDIATES.md

---

**🚀 Une fois Docker et Jenkins démarrés, tout le reste sera automatique !**
