# ⚡ INSTALLATION JENKINS - GUIDE ULTRA-RAPIDE

**Temps** : 15 minutes  
**But** : Installer Jenkins pour finaliser le projet DevOps

---

## 🎯 MÉTHODE RECOMMANDÉE : JENKINS WINDOWS

### ÉTAPE 1 : TÉLÉCHARGER (2 min)

1. **Ouvrez ce lien** : https://www.jenkins.io/download/
2. **Cliquez sur** : "Windows" (sous "Long-term Support")
3. **Téléchargez** le fichier `.msi` (environ 90 MB)
4. **Attendez** la fin du téléchargement

---

### ÉTAPE 2 : INSTALLER (5 min)

1. **Double-cliquez** sur le fichier `.msi` téléchargé
2. **Cliquez** : "Next" sur l'écran de bienvenue
3. **Destination** : Laissez par défaut `C:\Program Files\Jenkins`
4. **Cliquez** : "Next"
5. **Port** : Laissez `8080` (par défaut)
6. **Cliquez** : "Test Port" pour vérifier
   - ✅ Si "Port 8080 is available" → Parfait !
   - ❌ Si occupé → Changez en `8081`
7. **Java** : L'installateur utilise Java inclus
8. **Cliquez** : "Next" puis "Install"
9. **Attendez** l'installation (2-3 minutes)

**⚠️ IMPORTANT** : Une fenêtre va s'ouvrir avec le mot de passe !

---

### ÉTAPE 3 : RÉCUPÉRER LE MOT DE PASSE (1 min)

Pendant ou après l'installation, une fenêtre s'ouvre avec :

```
Jenkins initial setup is required.
An admin user has been created and a password generated.
Please use the following password to proceed to installation:

[UN LONG MOT DE PASSE ICI]

This may also be found at:
C:\Users\VotreNom\.jenkins\secrets\initialAdminPassword
```

**📝 COPIEZ CE MOT DE PASSE** (sélectionnez tout et Ctrl+C)

**OU** : Ouvrez le fichier mentionné avec Notepad

---

### ÉTAPE 4 : PREMIÈRE CONNEXION (3 min)

1. **Jenkins s'ouvre automatiquement** : http://localhost:8080
   - Si pas ouvert → Ouvrez manuellement http://localhost:8080

2. **Page "Unlock Jenkins"** :
   - Collez le mot de passe (Ctrl+V)
   - Cliquez "Continue"

3. **Page "Customize Jenkins"** :
   - Cliquez "Install suggested plugins" ✅
   - Attendez l'installation des plugins (2-3 minutes)

4. **Page "Create First Admin User"** :
   - Username : `admin` (ou votre choix)
   - Password : `admin` (ou un mot de passe simple)
   - Confirm password : `admin`
   - Full name : `Yosr Larbech`
   - Email : votre email
   - Cliquez "Save and Continue"

5. **Page "Instance Configuration"** :
   - Jenkins URL : `http://localhost:8080/`
   - Cliquez "Save and Finish"

6. **Cliquez** : "Start using Jenkins"

---

### ÉTAPE 5 : CONFIGURATION PROJET (15 min)

**✅ Jenkins est installé ! Maintenant suivez :**

#### A. Ajouter les Credentials (5 min)

```
Manage Jenkins → Manage Credentials → (global) → Add Credentials
```

**Credential 1 - Docker Hub** :
- Kind : `Username with password`
- Username : [VOTRE USERNAME DOCKER HUB]
- Password : [VOTRE PASSWORD DOCKER HUB]
- ID : `docker-hub-credentials` ⚠️
- Cliquez "Create"

**Credential 2 - SonarQube** :
- Kind : `Secret text`
- Secret : [TOKEN SONARQUBE - voir ci-dessous]
- ID : `sonar-token` ⚠️
- Cliquez "Create"

**Pour le token SonarQube** (si vous avez Docker) :
```powershell
docker compose up -d sonarqube
# Attendez 60s puis : http://localhost:9000
# Login : admin/admin → My Account → Security → Generate Token
```

#### B. Créer le Pipeline (5 min)

```
New Item → DevOps-AppGestionDesProjets-Pipeline → Pipeline → OK
```

**Configuration** :
- Definition : `Pipeline script from SCM`
- SCM : `Git`
- Repository : `https://github.com/yosr6/5SIM1-yosrLarbech.git`
- Branch : `*/main`
- Script Path : `Jenkinsfile`
- **Save**

#### C. Lancer le Build (5 min)

```
Build Now → #1 → Console Output
```

**Observez les 7 étapes** ✅

---

## 🚨 PROBLÈMES COURANTS

### Le port 8080 est occupé

**Solution** : Pendant l'installation, choisissez le port `8081`

Puis dans les guides, remplacez `8080` par `8081`

### Mot de passe perdu

**Trouvez le fichier** :
```powershell
Get-Content "C:\Users\$env:USERNAME\.jenkins\secrets\initialAdminPassword"
```

### Jenkins ne démarre pas

**Redémarrez le service** :
```powershell
# PowerShell en Administrateur
net stop jenkins
net start jenkins
```

---

## ✅ VÉRIFICATION

### Jenkins fonctionne ?

✅ **Ouvrez** : http://localhost:8080  
✅ **Page Jenkins** s'affiche  
✅ **Vous pouvez vous connecter**

---

## 📋 APRÈS L'INSTALLATION

**Suivez ce guide** : `LISEZ_MOI_EN_PREMIER.md`

Les 3 actions :
1. ✅ Credentials ajoutés
2. ✅ Pipeline créé
3. ✅ Build lancé

---

## 🎯 RÉSULTAT FINAL

Après le build Jenkins :

✅ Pipeline : 7 étapes VERTES  
✅ Image : Sur Docker Hub  
✅ Application : Déployée  
✅ Score : 100/100 + bonus

---

## ⏱️ TIMELINE COMPLÈTE

```
0-2 min    : Téléchargement Jenkins
2-7 min    : Installation
7-10 min   : Première configuration
10-15 min  : Plugins
15-20 min  : Credentials
20-25 min  : Pipeline
25-35 min  : Build
```

**TOTAL : 35 minutes**

---

## 🔗 LIENS DIRECTS

| Action | Lien |
|--------|------|
| **Télécharger Jenkins** | https://www.jenkins.io/download/ |
| **Votre GitHub** | https://github.com/yosr6/5SIM1-yosrLarbech |
| **Docker Hub** | https://hub.docker.com |

---

## 📞 BESOIN D'AIDE ?

Consultez :
- **AIDE_CONNEXION_JENKINS.md** - Problèmes de connexion
- **SOLUTION_IMMEDIATE.md** - Solutions alternatives
- **LISEZ_MOI_EN_PREMIER.md** - Guide complet

---

**🚀 TÉLÉCHARGEZ JENKINS MAINTENANT !**

https://www.jenkins.io/download/

**Puis suivez ce guide étape par étape !**
