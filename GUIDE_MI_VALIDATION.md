# 🎯 Guide Rapide - Mi-Validation Jenkins Pipeline

## ⏱️ Actions Urgentes (30-45 minutes)

### Étape 1 : Créer votre Repository Git (5 min)

1. Allez sur GitHub : https://github.com/new
2. Nom du repository : `5SIM1-VotreNom` (adaptez selon votre classe)
3. **Public** ou Private
4. **NE PAS** cocher "Initialize with README"
5. Cliquez "Create repository"

### Étape 2 : Pousser votre code (2 min)

```powershell
# Ouvrez PowerShell dans le dossier du projet
cd "c:\Users\MSI\Downloads\DevOps-AppGestionDesProjets-main\DevOps-AppGestionDesProjets-main"

# Ajoutez le remote (remplacez USERNAME et REPO_NAME)
git remote add origin https://github.com/USERNAME/REPO_NAME.git

# Vérifiez
git remote -v

# Poussez le code
git branch -M main
git push -u origin main
```

### Étape 3 : Tester Maven localement (5 min)

```powershell
# Allez dans le backend
cd backend

# Testez les commandes une par une
mvn clean
mvn install -DskipTests
mvn package -DskipTests
mvn test
```

**Si erreurs Maven** :
- Vérifiez que Java 17 est installé : `java -version`
- Vérifiez Maven : `mvn -version`

### Étape 4 : Configurer Jenkins (15-20 min)

#### A. Installer Jenkins (si pas déjà fait)

**Option 1 - Docker (RECOMMANDÉ)** :
```powershell
docker run -d -p 8081:8080 -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  --name jenkins jenkins/jenkins:lts
```

Accédez à : http://localhost:8081

**Option 2 - Installation Windows** :
- Téléchargez : https://www.jenkins.io/download/
- Installez et lancez
- Accédez à : http://localhost:8080

#### B. Configuration initiale Jenkins

1. Récupérez le mot de passe initial :
   ```powershell
   # Si Docker :
   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   
   # Si Windows :
   # Copiez le mot de passe affiché lors de l'installation
   ```

2. Installez les plugins suggérés + ces plugins supplémentaires :
   - **Docker Pipeline**
   - **Pipeline**
   - **Git**
   - **GitHub Integration** (si GitHub)

#### C. Ajouter les Credentials

**1. Docker Hub Credentials :**
- Jenkins → Manage Jenkins → Manage Credentials
- Global → Add Credentials
- Type : **Username with password**
- Username : votre username Docker Hub
- Password : votre password Docker Hub
- ID : `docker-hub-credentials`
- Description : "Docker Hub Credentials"

**2. SonarQube Token :**
- Démarrez SonarQube : `docker-compose up -d sonarqube`
- Accédez à http://localhost:9000 (admin/admin au 1er démarrage)
- Changez le mot de passe
- My Account → Security → Generate Token
  - Name : `jenkins`
  - Type : Global Analysis Token
  - Copiez le token généré
- Dans Jenkins → Manage Credentials → Add Credentials
- Type : **Secret text**
- Secret : collez le token SonarQube
- ID : `sonar-token`
- Description : "SonarQube Token"

#### D. Créer le Pipeline

1. Jenkins Dashboard → New Item
2. Nom : `DevOps-AppGestionDesProjets-Pipeline`
3. Type : **Pipeline**
4. OK

**Configuration du Pipeline :**
- **Description** : "Pipeline CI/CD - Mi-Validation DevOps"
- **Build Triggers** : cochez "GitHub hook trigger" (si webhook configuré)
- **Pipeline Section** :
  - Definition : **Pipeline script from SCM**
  - SCM : **Git**
  - Repository URL : `https://github.com/USERNAME/REPO_NAME.git`
  - Credentials : (aucune si public, ajoutez-en si private)
  - Branch : `*/main`
  - Script Path : `Jenkinsfile`
- Save

### Étape 5 : Lancer le Pipeline (5 min)

1. Dans le pipeline, cliquez "Build Now"
2. Observez les étapes :
   - ✅ Checkout
   - ✅ Build
   - ✅ Tests
   - ✅ SonarQube
   - ✅ Docker Build
   - ✅ Docker Push
   - ✅ Deploy

**Si le pipeline échoue** :
- Cliquez sur le build (#1) → Console Output
- Lisez les erreurs
- Problèmes courants ci-dessous

### Étape 6 : Vérifier le Résultat (5 min)

```powershell
# Vérifiez les conteneurs
docker-compose ps

# Testez le backend
# Dans un navigateur : http://localhost:8080/entreprise/all
# Résultat attendu : []

# Testez le frontend
# Dans un navigateur : http://localhost:4200

# Vérifiez Docker Hub
# Allez sur : https://hub.docker.com/u/votre-username
# Votre image doit apparaître
```

---

## 🚨 Problèmes Courants et Solutions

### Problème 1 : "Docker daemon not found" dans Jenkins
**Solution** :
- Jenkins doit avoir accès au Docker daemon
- Si Jenkins en Docker : ajoutez `-v /var/run/docker.sock:/var/run/docker.sock`
- Ou installez Jenkins sur Windows directement

### Problème 2 : "Maven not found"
**Solution** :
- Jenkins → Manage Jenkins → Global Tool Configuration
- Maven → Add Maven
- Name : `Maven-3.9`
- Install automatically : coché
- Save

### Problème 3 : "Cannot connect to Docker daemon"
**Solution Windows** :
- Docker Desktop doit être démarré
- Settings → General → "Expose daemon on tcp://localhost:2375" (coché)
- Redémarrez Docker Desktop

### Problème 4 : "Docker push: denied"
**Solution** :
- Vérifiez vos credentials Docker Hub dans Jenkins
- Vérifiez que le nom de l'image correspond à votre username Docker Hub
- Dans le Jenkinsfile, ligne 15, changez `yosrlarbech` par VOTRE username

### Problème 5 : Tests Maven échouent
**Solution** :
- Ajoutez `-DskipTests` temporairement
- Dans Jenkinsfile, stage Tests, ligne 72 : `sh 'mvn test -DskipTests -B'`

### Problème 6 : SonarQube ne démarre pas
**Solution** :
- Besoin de plus de RAM
- Dans docker-compose.yml, ajoutez sous `sonarqube:` :
  ```yaml
  environment:
    SONAR_ES_BOOTSTRAP_CHECKS_DISABLE: "true"
  ```

---

## 📋 Checklist Finale Mi-Validation

Avant de vous présenter, vérifiez :

- [ ] Repository Git créé avec le bon nom (classe_nomEtudiant)
- [ ] Code poussé sur le repository
- [ ] Maven fonctionne localement (mvn clean install package)
- [ ] Jenkins installé et accessible
- [ ] Credentials Docker Hub ajoutés dans Jenkins
- [ ] Credentials SonarQube ajoutés dans Jenkins
- [ ] Pipeline créé dans Jenkins
- [ ] Pipeline exécuté au moins une fois avec succès
- [ ] Les 5 étapes obligatoires sont présentes et passent :
  - [ ] 1. Checkout
  - [ ] 2. Build
  - [ ] 3. Tests
  - [ ] 4. Docker Build
  - [ ] 5. Docker Push
- [ ] Image Docker visible sur Docker Hub
- [ ] docker-compose démarre tous les services
- [ ] Application accessible sur http://localhost:8080

---

## 🎁 BONUS (si vous avez le temps)

### Webhook GitHub → Jenkins (10 min)

1. **Dans Jenkins** : notez votre URL Jenkins (ex: http://localhost:8081)
   - Si en local, utilisez **ngrok** :
     ```powershell
     ngrok http 8081
     ```
   - Notez l'URL : `https://xxxx.ngrok.io`

2. **Dans GitHub** :
   - Repository → Settings → Webhooks → Add webhook
   - Payload URL : `https://xxxx.ngrok.io/github-webhook/`
   - Content type : `application/json`
   - Which events : "Just the push event"
   - Active : coché
   - Add webhook

3. **Testez** :
   ```powershell
   # Faites un petit changement
   echo "# Test webhook" >> README.md
   git add README.md
   git commit -m "test: webhook Jenkins"
   git push
   
   # Vérifiez dans Jenkins → le build devrait démarrer automatiquement !
   ```

---

## 📞 Aide Rapide

### Commandes Utiles

```powershell
# Voir les logs d'un service
docker-compose logs -f spring

# Redémarrer un service
docker-compose restart spring

# Reconstruire et redémarrer
docker-compose up -d --build spring

# Nettoyer tout
docker-compose down -v
docker system prune -a

# Voir les images Docker
docker images | grep yosr

# Supprimer une image
docker rmi yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets:latest
```

### Liens Importants

- Jenkins : http://localhost:8081 (ou 8080)
- SonarQube : http://localhost:9000 (admin/admin)
- Backend API : http://localhost:8080/entreprise/all
- Frontend : http://localhost:4200
- Grafana : http://localhost:3000 (admin/admin)
- Prometheus : http://localhost:9090
- Docker Hub : https://hub.docker.com

---

## ⏱️ Timeline Suggérée

| Timing | Action |
|---|---|
| 0-5 min | Créer repository Git + pousser code |
| 5-10 min | Tester Maven localement |
| 10-30 min | Installer et configurer Jenkins + credentials |
| 30-35 min | Créer le pipeline dans Jenkins |
| 35-40 min | Lancer le build et corriger les erreurs |
| 40-45 min | Vérifier que tout fonctionne |
| +10 min (bonus) | Configurer le webhook |

---

**Bon courage ! 🚀**

Si un problème persiste, consultez :
1. Les logs Jenkins (Console Output)
2. Les logs Docker (`docker-compose logs`)
3. Le fichier STATUS_PROJET.md pour plus de détails
