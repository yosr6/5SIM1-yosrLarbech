# 🔧 Configuration Jenkins - Port 8081

**Jenkins URL** : http://localhost:8081  
**Repository GitHub** : https://github.com/yosr6/5SIM1-yosrLarbech.git

---

## ⚡ ACTIONS RAPIDES (15 minutes)

### 🌐 Étape 0 : Ouvrir Jenkins

**Option A - Ouvrir manuellement** :
Allez sur : **http://localhost:8081**

**Option B - Script automatique** :
```powershell
.\open-jenkins.ps1
```

Le script détectera automatiquement votre port Jenkins et ouvrira la page.

---

## 📋 Configuration en 3 Étapes

### ✅ ÉTAPE 1 : Ajouter les Credentials Jenkins (5 min)

1. Dans Jenkins (http://localhost:8081), cliquez : **Manage Jenkins**
2. Cliquez : **Manage Credentials**
3. Cliquez : **System** ou **(global)** dans la colonne "Domains"
4. Cliquez : **Global credentials (unrestricted)**
5. Cliquez : **Add Credentials** (bouton en haut à gauche)

#### Credential 1 : Docker Hub

```
Kind             : Username with password
Scope            : Global
Username         : [VOTRE USERNAME DOCKER HUB]
Password         : [VOTRE PASSWORD DOCKER HUB]
ID               : docker-hub-credentials
Description      : Docker Hub Credentials
```

**⚠️ TRÈS IMPORTANT** : L'ID doit être **EXACTEMENT** `docker-hub-credentials` !

Cliquez **Create**

#### Credential 2 : SonarQube Token

**D'abord, démarrez SonarQube** :
```powershell
# Dans le dossier du projet
docker-compose up -d sonarqube

# Attendez 60 secondes
Start-Sleep -Seconds 60
```

**Ensuite, générez le token** :
1. Ouvrez : **http://localhost:9000**
2. Login : `admin` / Password : `admin`
3. Au premier login, changez le mot de passe (ex: `admin123`)
4. Cliquez sur l'icône utilisateur en haut à droite → **My Account**
5. Onglet **Security**
6. Section "Generate Tokens" :
   - Name : `jenkins`
   - Type : `Global Analysis Token`
   - Expires in : `No expiration`
7. Cliquez **Generate**
8. **COPIEZ LE TOKEN** (il ne sera plus affiché !)

**Ajoutez le token dans Jenkins** :
1. Retournez dans Jenkins : http://localhost:8081
2. Manage Jenkins → Manage Credentials → Global → Add Credentials

```
Kind             : Secret text
Scope            : Global
Secret           : [COLLEZ LE TOKEN SONARQUBE ICI]
ID               : sonar-token
Description      : SonarQube Token
```

**⚠️ TRÈS IMPORTANT** : L'ID doit être **EXACTEMENT** `sonar-token` !

Cliquez **Create**

---

### ✅ ÉTAPE 2 : Créer le Pipeline Jenkins (5 min)

1. Retournez au **Dashboard Jenkins** : http://localhost:8081
2. Cliquez : **New Item** (ou "Nouvel élément" en haut à gauche)
3. Remplissez :
   - **Enter an item name** : `DevOps-AppGestionDesProjets-Pipeline`
   - **Type** : Cochez **Pipeline**
4. Cliquez **OK**

#### Configuration du Pipeline

**Section "General"** :
- **Description** : `Pipeline CI/CD - Mi-Validation DevOps - Application Gestion des Projets`

**Section "Build Triggers"** (optionnel mais recommandé) :
- Cochez : ☑ **GitHub hook trigger for GITScm polling**

**Section "Pipeline"** (LE PLUS IMPORTANT !) :
- **Definition** : Sélectionnez `Pipeline script from SCM`
- **SCM** : Sélectionnez `Git`
- **Repository URL** : `https://github.com/yosr6/5SIM1-yosrLarbech.git`
- **Credentials** : Laissez `- none -` (repository public)
- **Branches to build** : `*/main`
- **Script Path** : `Jenkinsfile`
- **Lightweight checkout** : ☑ Coché (par défaut)

**Cliquez Save** (tout en bas)

---

### ✅ ÉTAPE 3 : Lancer le Premier Build (5 min)

1. Vous êtes maintenant sur la page du pipeline `DevOps-AppGestionDesProjets-Pipeline`
2. Dans le menu à gauche, cliquez : **Build Now**
3. Le build démarre ! Dans "Build History", cliquez sur **#1**
4. Cliquez : **Console Output** pour voir les logs en temps réel

#### Étapes à Observer

Le pipeline exécutera **7 étapes** :

```
✅ ÉTAPE 1 : Checkout
   → Récupération du code depuis GitHub

✅ ÉTAPE 2 : Build
   → mvn clean install
   → mvn package
   → Génération du JAR

✅ ÉTAPE 3 : Tests
   → mvn test
   → Génération des rapports JUnit

✅ ÉTAPE 4 : SonarQube (BONUS)
   → Analyse qualité du code
   → Rapport disponible sur http://localhost:9000

✅ ÉTAPE 5 : Docker Build
   → Construction de l'image Docker
   → Tag : latest + numéro de build

✅ ÉTAPE 6 : Docker Push
   → Publication sur Docker Hub
   → Image accessible publiquement

✅ ÉTAPE 7 : Deploy (BONUS)
   → docker-compose up -d
   → Démarrage de tous les services
```

**Durée estimée du build** : 5-10 minutes

---

## ✅ Vérifications Post-Build

### 1. Pipeline Jenkins

Le build doit afficher :
- ✅ Toutes les étapes en **VERT**
- ✅ Message final : **"Finished: SUCCESS"**

### 2. Docker Hub

1. Allez sur : **https://hub.docker.com**
2. Connectez-vous avec vos identifiants
3. Allez dans **Repositories**
4. Vous devez voir votre image avec 2 tags :
   - `latest`
   - `1` (numéro du build)

### 3. Application Déployée

Si le déploiement automatique a réussi :

```powershell
# Vérifier les conteneurs
docker-compose ps

# Tous les services doivent être "Up"
```

**Testez les endpoints** :
- Backend API : http://localhost:8080/entreprise/all → Doit retourner `[]`
- Frontend : http://localhost:4200
- SonarQube : http://localhost:9000
- Grafana : http://localhost:3000 (admin/admin)
- Prometheus : http://localhost:9090

---

## 🚨 Résolution de Problèmes

### Problème : "Docker daemon not found"

**Solution** :
1. Vérifiez que Docker Desktop est démarré
2. Dans Docker Desktop : Settings → General
3. Cochez "Expose daemon on tcp://localhost:2375"
4. Redémarrez Docker Desktop
5. Relancez le build dans Jenkins

### Problème : "Invalid credentials" lors du Docker Push

**Solution** :
1. Vérifiez vos identifiants Docker Hub
2. Dans Jenkins : Manage Jenkins → Manage Credentials
3. Cliquez sur `docker-hub-credentials` → Update
4. Vérifiez le username et password
5. Assurez-vous que l'ID est exactement `docker-hub-credentials`
6. Relancez le build

### Problème : "Cannot connect to SonarQube"

**Solution** :
```powershell
# Démarrez SonarQube
docker-compose up -d sonarqube

# Attendez 60 secondes
Start-Sleep -Seconds 60

# Vérifiez qu'il est accessible
Invoke-WebRequest -Uri "http://localhost:9000" -Method Head
```

Si toujours un problème, régénérez le token et mettez-le à jour dans Jenkins.

### Problème : Tests Maven échouent

**Cause** : MySQL non disponible lors des tests

**Solution 1 - Démarrer MySQL d'abord** :
```powershell
docker-compose up -d mysql
Start-Sleep -Seconds 20
```

**Solution 2 - Passer les tests temporairement** :
Modifiez le Jenkinsfile ligne 72 :
```groovy
sh 'mvn test -DskipTests -B'
```

Commitez et pushez :
```powershell
git add Jenkinsfile
git commit -m "fix: skip tests temporarily"
git push
```

---

## 📸 Captures d'Écran pour la Validation

Préparez ces captures :

1. **Pipeline Jenkins** : Vue avec les 7 étapes VERTES
2. **Console Output** : Dernières lignes avec "Finished: SUCCESS"
3. **Docker Hub** : Page de votre repository avec l'image
4. **Application** : http://localhost:8080/entreprise/all affichant `[]`

---

## 🔗 Liens Rapides

| Service | URL | Login |
|---------|-----|-------|
| **Jenkins** | http://localhost:8081 | Vos identifiants |
| **SonarQube** | http://localhost:9000 | admin/admin123 |
| **Backend API** | http://localhost:8080/entreprise/all | - |
| **Frontend** | http://localhost:4200 | - |
| **Grafana** | http://localhost:3000 | admin/admin |
| **Prometheus** | http://localhost:9090 | - |
| **Docker Hub** | https://hub.docker.com | Vos identifiants |
| **GitHub Repo** | https://github.com/yosr6/5SIM1-yosrLarbech | - |

---

## 📋 Checklist Finale

Avant de valider, vérifiez :

- [ ] Jenkins accessible sur http://localhost:8081
- [ ] Credential Docker Hub ajouté (ID: `docker-hub-credentials`)
- [ ] Credential SonarQube ajouté (ID: `sonar-token`)
- [ ] Pipeline créé : `DevOps-AppGestionDesProjets-Pipeline`
- [ ] Repository GitHub configuré : `https://github.com/yosr6/5SIM1-yosrLarbech.git`
- [ ] Build lancé avec succès
- [ ] Les 7 étapes sont VERTES
- [ ] Image visible sur Docker Hub
- [ ] Application accessible (optionnel)

---

## ⏱️ Timeline

```
0-1 min    : Ouvrir Jenkins (http://localhost:8081)
1-6 min    : Ajouter les 2 credentials
6-11 min   : Créer le pipeline
11-12 min  : Lancer "Build Now"
12-20 min  : Attendre la fin du build
```

**TOTAL** : ~20 minutes

---

## 🎁 BONUS : Webhook GitHub (Optionnel - 5 min)

Pour déclencher automatiquement le build à chaque push :

### Dans GitHub :

1. Repository : https://github.com/yosr6/5SIM1-yosrLarbech
2. **Settings** → **Webhooks** → **Add webhook**
3. Remplissez :
   - **Payload URL** : `http://VOTRE_IP_PUBLIQUE:8081/github-webhook/`
   - **Content type** : `application/json`
   - **Which events** : Just the push event
   - **Active** : ☑ Coché
4. **Add webhook**

**Note** : Si Jenkins est en local, utilisez **ngrok** :
```powershell
ngrok http 8081
# Utilisez l'URL ngrok dans le webhook
```

### Test du Webhook :

```powershell
# Faites un petit changement
echo "# Test webhook" >> README.md
git add README.md
git commit -m "test: webhook Jenkins"
git push

# Le build devrait démarrer automatiquement dans Jenkins !
```

---

## 🎯 Résultat Final Attendu

**Console Output du build** :

```
✅ ÉTAPE 1 – Checkout : récupération du code depuis GitHub
✅ ÉTAPE 2 – Build : mvn clean install package
   BUILD SUCCESS
   JAR archivé : backend-1.0.0.jar
✅ ÉTAPE 3 – Tests unitaires
   Tests passés (ou échoués si MySQL non dispo)
✅ BONUS – Analyse qualité SonarQube
   Rapport SonarQube disponible : http://localhost:9000
✅ ÉTAPE 4 – Docker Build
   Image construite : yosrlarbech/...:latest
✅ ÉTAPE 5 – Docker Push vers hub.docker.com
   Image publiée : https://hub.docker.com/r/yosrlarbech/...
✅ BONUS – Déploiement docker-compose
   Application déployée : http://localhost:8080

✅ Pipeline RÉUSSI – Build #1
Image Docker Hub : yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets:1
Backend : http://localhost:8080/entreprise/all
SonarQube : http://localhost:9000
Grafana : http://localhost:3000 (admin/admin)
```

---

**🚀 C'EST PARTI ! Ouvrez http://localhost:8081 et suivez les 3 étapes !**

**Temps estimé total : 15-20 minutes**
