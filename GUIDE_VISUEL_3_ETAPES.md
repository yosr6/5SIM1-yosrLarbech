# 🎯 GUIDE VISUEL - 3 ÉTAPES SIMPLES

**Jenkins** : http://localhost:8081  
**Temps total** : 15 minutes

---

## 📍 ÉTAPE 1/3 : CREDENTIALS DOCKER HUB (5 min)

### 🖥️ Dans Jenkins (http://localhost:8081)

```
Cliquez sur : Manage Jenkins
              ⬇️
         Manage Credentials
              ⬇️
         (global) domain
              ⬇️
         Add Credentials
```

### 📝 Remplissez le formulaire :

```
┌─────────────────────────────────────────┐
│ Kind: Username with password            │
├─────────────────────────────────────────┤
│ Scope: Global                           │
├─────────────────────────────────────────┤
│ Username: [VOTRE_USERNAME_DOCKER_HUB]   │
├─────────────────────────────────────────┤
│ Password: [VOTRE_PASSWORD_DOCKER_HUB]   │
├─────────────────────────────────────────┤
│ ID: docker-hub-credentials              │ ⚠️ EXACTEMENT ÇA !
├─────────────────────────────────────────┤
│ Description: Docker Hub Credentials     │
└─────────────────────────────────────────┘

[Create] ← Cliquez ici
```

### ✅ Vérification
Vous devez voir : `docker-hub-credentials` dans la liste

---

## 📍 ÉTAPE 2/3 : CREDENTIAL SONARQUBE (5 min)

### 🚀 D'abord, démarrez SonarQube

**Dans PowerShell** :
```powershell
cd "c:\Users\MSI\Downloads\DevOps-AppGestionDesProjets-main\DevOps-AppGestionDesProjets-main"
docker-compose up -d sonarqube
```

**Attendez 60 secondes...**

### 🔑 Générez le token SonarQube

1. **Ouvrez** : http://localhost:9000
2. **Login** : 
   - Username : `admin`
   - Password : `admin`
3. **Changez le password** (ex: `admin123`)
4. **Cliquez** : Icône utilisateur (en haut à droite) → **My Account**
5. **Onglet** : **Security**
6. **Section** : Generate Tokens
   ```
   Name: jenkins
   Type: Global Analysis Token
   Expires: No expiration
   ```
7. **Cliquez** : **Generate**
8. **⚠️ COPIEZ LE TOKEN** (sélectionnez tout et Ctrl+C)

### 🖥️ Ajoutez dans Jenkins

Retournez sur Jenkins : http://localhost:8081

```
Manage Jenkins
     ⬇️
Manage Credentials
     ⬇️
(global) domain
     ⬇️
Add Credentials
```

### 📝 Remplissez le formulaire :

```
┌─────────────────────────────────────────┐
│ Kind: Secret text                       │
├─────────────────────────────────────────┤
│ Scope: Global                           │
├─────────────────────────────────────────┤
│ Secret: [COLLEZ_LE_TOKEN_ICI]          │ ← Ctrl+V
├─────────────────────────────────────────┤
│ ID: sonar-token                         │ ⚠️ EXACTEMENT ÇA !
├─────────────────────────────────────────┤
│ Description: SonarQube Token            │
└─────────────────────────────────────────┘

[Create] ← Cliquez ici
```

### ✅ Vérification
Vous devez voir : `sonar-token` dans la liste

---

## 📍 ÉTAPE 3/3 : CRÉER LE PIPELINE (5 min)

### 🖥️ Dans Jenkins (http://localhost:8081)

1. **Retournez** au Dashboard (cliquez sur le logo Jenkins en haut à gauche)

2. **Cliquez** : **New Item** (menu à gauche)

3. **Remplissez** :
   ```
   ┌─────────────────────────────────────────────────┐
   │ Enter an item name:                             │
   │ DevOps-AppGestionDesProjets-Pipeline           │
   └─────────────────────────────────────────────────┘
   
   Type: ☑ Pipeline
   
   [OK] ← Cliquez ici
   ```

### ⚙️ Configuration du Pipeline

**Page de configuration qui s'ouvre** :

#### Section "General"
```
Description: Pipeline CI/CD - Mi-Validation DevOps
```

#### Section "Build Triggers" (optionnel)
```
☑ GitHub hook trigger for GITScm polling
```

#### Section "Pipeline" (LE PLUS IMPORTANT !)

```
┌─────────────────────────────────────────────────┐
│ Definition: Pipeline script from SCM            │ ← Sélectionnez
├─────────────────────────────────────────────────┤
│ SCM: Git                                        │ ← Sélectionnez
├─────────────────────────────────────────────────┤
│ Repository URL:                                 │
│ https://github.com/yosr6/5SIM1-yosrLarbech.git │ ← Copiez-collez
├─────────────────────────────────────────────────┤
│ Credentials: - none -                           │ ← Laissez comme ça
├─────────────────────────────────────────────────┤
│ Branches to build:                              │
│ Branch Specifier: */main                        │
├─────────────────────────────────────────────────┤
│ Script Path: Jenkinsfile                        │
└─────────────────────────────────────────────────┘

[Save] ← Cliquez ici (tout en bas)
```

---

## 🚀 LANCER LE BUILD !

### 🎯 Vous êtes maintenant sur la page du pipeline

```
Menu à gauche:
     ⬇️
Build Now  ← CLIQUEZ ICI !
```

### 📊 Observer le Build

```
Build History (menu à gauche)
     ⬇️
#1  ← Cliquez sur le numéro
     ⬇️
Console Output  ← Cliquez ici
```

### 🎉 Étapes à observer (5-10 minutes)

```
✅ ÉTAPE 1 : Checkout
   → Récupération du code depuis GitHub

✅ ÉTAPE 2 : Build
   → mvn clean install
   → mvn package
   → BUILD SUCCESS

✅ ÉTAPE 3 : Tests
   → mvn test

✅ ÉTAPE 4 : SonarQube (BONUS)
   → Analyse qualité
   → Rapport : http://localhost:9000

✅ ÉTAPE 5 : Docker Build
   → Successfully built...

✅ ÉTAPE 6 : Docker Push
   → Pushing to Docker Hub...
   → Image publiée !

✅ ÉTAPE 7 : Deploy (BONUS)
   → docker-compose up -d
   → Application déployée !

📢 Finished: SUCCESS ✅
```

---

## ✅ VÉRIFICATIONS FINALES

### 1. Pipeline Jenkins

```
Toutes les étapes : ✅ VERT
Message final     : Finished: SUCCESS
```

### 2. Docker Hub

1. Ouvrez : https://hub.docker.com
2. Connectez-vous
3. Allez dans **Repositories**
4. Vous devez voir votre image avec 2 tags :
   - `latest`
   - `1`

### 3. Application

```powershell
# Vérifiez les conteneurs
docker-compose ps

# Testez l'API
curl http://localhost:8080/entreprise/all
# Résultat attendu: []
```

**Dans le navigateur** :
- Backend : http://localhost:8080/entreprise/all → `[]`
- Frontend : http://localhost:4200
- SonarQube : http://localhost:9000
- Grafana : http://localhost:3000 (admin/admin)

---

## 🚨 PROBLÈMES COURANTS

### ❌ "Docker daemon not found"
```
Solution: Démarrez Docker Desktop
```

### ❌ "Cannot connect to SonarQube"
```powershell
docker-compose up -d sonarqube
Start-Sleep -Seconds 60
```

### ❌ "Invalid credentials" (Docker Push)
```
Solution: Vérifiez vos identifiants Docker Hub
         L'ID doit être: docker-hub-credentials
```

### ❌ Tests Maven échouent
```powershell
docker-compose up -d mysql
Start-Sleep -Seconds 20
```

---

## 📸 CAPTURES D'ÉCRAN POUR LA VALIDATION

Prenez des captures de :

1. ✅ **Pipeline Jenkins** : Vue avec les 7 étapes VERTES
2. ✅ **Console Output** : "Finished: SUCCESS"
3. ✅ **Docker Hub** : Votre image publiée
4. ✅ **Application** : http://localhost:8080/entreprise/all

---

## 🎯 CHECKLIST FINALE

- [ ] Credential Docker Hub ajouté (ID: `docker-hub-credentials`)
- [ ] Credential SonarQube ajouté (ID: `sonar-token`)
- [ ] Pipeline créé : `DevOps-AppGestionDesProjets-Pipeline`
- [ ] Build lancé : "Build Now"
- [ ] Console Output ouvert
- [ ] 7 étapes observées
- [ ] "Finished: SUCCESS"
- [ ] Image visible sur Docker Hub
- [ ] Application accessible

---

## 🏆 RÉSULTAT FINAL

```
✅ Pipeline Jenkins    : SUCCESS
✅ Docker Hub          : Image publiée
✅ Application         : Déployée
✅ Mi-Validation       : VALIDÉE !
```

---

## 🎉 FÉLICITATIONS !

**Vous avez terminé le projet DevOps !**

**Score attendu : 100/100 + BONUS**

---

**🔗 LIENS RAPIDES**

- Jenkins : http://localhost:8081
- GitHub : https://github.com/yosr6/5SIM1-yosrLarbech
- Docker Hub : https://hub.docker.com

---

**⏱️ TEMPS TOTAL : ~15 minutes**

**🚀 BON COURAGE !**
