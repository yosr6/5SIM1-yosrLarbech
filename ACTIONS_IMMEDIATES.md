# ⚡ ACTIONS IMMÉDIATES - Configuration Jenkins

**Temps estimé** : 15 minutes  
**Prérequis** : Jenkins déjà installé ✅

---

## 🎯 3 Actions Simples à Faire Maintenant

### ✅ ACTION 1 : Ouvrir Jenkins (30 secondes)

1. Ouvrez votre navigateur
2. Allez sur : **http://localhost:8080**
3. Connectez-vous avec vos identifiants Jenkins

---

### ✅ ACTION 2 : Ajouter les Credentials (5 minutes)

#### A. Credential Docker Hub

1. Dans Jenkins, cliquez : **Manage Jenkins**
2. Cliquez : **Manage Credentials**
3. Cliquez : **(global)** dans la colonne "Domains"
4. Cliquez : **Add Credentials** (bouton en haut à gauche)
5. Remplissez :

```
Kind             : Username with password
Scope            : Global
Username         : [VOTRE USERNAME DOCKER HUB]
Password         : [VOTRE PASSWORD DOCKER HUB]
ID               : docker-hub-credentials
Description      : Docker Hub Credentials
```

6. Cliquez **Create**

#### B. Credential SonarQube

**D'abord, démarrez SonarQube** :
```powershell
docker-compose up -d sonarqube
```

Attendez 60 secondes, puis :

1. Ouvrez : **http://localhost:9000**
2. Login : `admin` / Password : `admin`
3. Changez le mot de passe (ex: `admin123`)
4. Cliquez sur l'icône utilisateur (en haut à droite) → **My Account**
5. Onglet **Security**
6. Section "Generate Tokens" :
   - Name : `jenkins`
   - Type : `Global Analysis Token`
   - Cliquez **Generate**
7. **COPIEZ LE TOKEN** (important !)

Retournez dans Jenkins :

1. **Manage Jenkins** → **Manage Credentials** → **(global)** → **Add Credentials**
2. Remplissez :

```
Kind             : Secret text
Scope            : Global
Secret           : [COLLEZ LE TOKEN SONARQUBE]
ID               : sonar-token
Description      : SonarQube Token
```

3. Cliquez **Create**

---

### ✅ ACTION 3 : Créer le Pipeline (5 minutes)

1. Retournez au **Dashboard Jenkins** (cliquez sur le logo Jenkins en haut à gauche)
2. Cliquez : **New Item** (ou "Nouvel élément")
3. Remplissez :
   - **Nom** : `DevOps-AppGestionDesProjets-Pipeline`
   - **Type** : Cochez **Pipeline**
4. Cliquez **OK**

**Configuration du Pipeline** :

Dans la page de configuration qui s'ouvre :

**Section "General"** :
- Description : `Pipeline CI/CD - Mi-Validation DevOps`

**Section "Build Triggers"** (optionnel) :
- Cochez : ☑ **GitHub hook trigger for GITScm polling**

**Section "Pipeline"** (LE PLUS IMPORTANT !) :
- **Definition** : Sélectionnez `Pipeline script from SCM`
- **SCM** : Sélectionnez `Git`
- **Repository URL** : `https://github.com/yosr6/5SIM1-yosrLarbech.git`
- **Credentials** : Laissez `- none -` (repo public)
- **Branches to build** : `*/main`
- **Script Path** : `Jenkinsfile`

Cliquez **Save** (tout en bas)

---

### ✅ ACTION 4 : Lancer le Build (1 minute)

1. Vous êtes maintenant sur la page du pipeline
2. Cliquez : **Build Now** (menu à gauche)
3. Le build démarre ! Cliquez sur **#1** dans la section "Build History"
4. Cliquez : **Console Output** pour voir les logs en temps réel

**Attendez que le build se termine** (5-10 minutes)

---

## 🎉 Résultat Attendu

Le pipeline doit afficher **7 étapes VERTES** :

```
✅ Checkout          Récupération du code
✅ Build             Compilation Maven
✅ Tests             Tests unitaires
✅ SonarQube         Analyse qualité
✅ Docker Build      Construction image
✅ Docker Push       Publication sur Docker Hub
✅ Deploy            Déploiement services
```

**Console Output final** : `Finished: SUCCESS` 🎉

---

## 📸 Captures d'Écran à Prendre

Pour la validation, prenez des captures de :

1. **Pipeline Jenkins** avec les 7 étapes VERTES
2. **Console Output** avec "Finished: SUCCESS"
3. **Docker Hub** : https://hub.docker.com (votre image doit apparaître)
4. **Application** : http://localhost:8080/entreprise/all

---

## 🚨 Si le Build Échoue

### Erreur : "Docker daemon not found"
**Solution** : Vérifiez que Docker Desktop est démarré

### Erreur : "Invalid credentials" (Docker Push)
**Solution** : Vérifiez les credentials Docker Hub dans Jenkins

### Erreur : "Cannot connect to SonarQube"
**Solution** : 
```powershell
docker-compose up -d sonarqube
Start-Sleep -Seconds 60
```

### Erreur : Tests Maven échouent
**Solution** : Démarrez MySQL d'abord :
```powershell
docker-compose up -d mysql
```

---

## 📊 Checklist Rapide

Avant de lancer le build, vérifiez :

- [ ] Jenkins accessible sur http://localhost:8080
- [ ] Credential Docker Hub ajouté (ID: `docker-hub-credentials`)
- [ ] Credential SonarQube ajouté (ID: `sonar-token`)
- [ ] Pipeline créé : `DevOps-AppGestionDesProjets-Pipeline`
- [ ] Repository GitHub configuré dans le pipeline
- [ ] Docker Desktop démarré
- [ ] SonarQube démarré : `docker-compose up -d sonarqube`

**Si tout est coché ✅, lancez le build !**

---

## 🔗 Liens Rapides

| Service | URL | Login |
|---------|-----|-------|
| Jenkins | http://localhost:8080 | Vos identifiants |
| SonarQube | http://localhost:9000 | admin/admin123 |
| Backend | http://localhost:8080/entreprise/all | - |
| Frontend | http://localhost:4200 | - |
| Grafana | http://localhost:3000 | admin/admin |
| Docker Hub | https://hub.docker.com | Vos identifiants |
| GitHub Repo | https://github.com/yosr6/5SIM1-yosrLarbech | - |

---

## 📄 Fichiers d'Aide

| Fichier | Usage |
|---------|-------|
| **JENKINS_CONFIG_GUIDE.md** | Guide détaillé complet |
| **JENKINS_CREDENTIALS_INFO.txt** | Toutes les infos credentials |
| **auto-setup-jenkins.ps1** | Script d'aide automatique |

---

## ⏱️ Timeline

```
0-1 min    : Ouvrir Jenkins
1-6 min    : Ajouter credentials Docker Hub + SonarQube
6-11 min   : Créer le pipeline
11-12 min  : Lancer le build
12-20 min  : Attendre la fin du build
```

**TOTAL** : ~20 minutes

---

**C'EST PARTI ! Suivez ces 4 actions et votre pipeline sera opérationnel ! 🚀**

**ASTUCE** : Gardez ce fichier ouvert pendant que vous configurez Jenkins
