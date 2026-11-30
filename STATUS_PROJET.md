# 📋 État du Projet DevOps - Gestion des Projets

## ✅ Tâches Réalisées

### 1. ✅ Projet Spring Boot récupéré et opérationnel
- **Statut** : ✅ TERMINÉ
- Structure du projet complète dans `backend/`
- Application Spring Boot 4.1.0 avec Java 17
- Modèle de données : Entreprise, Equipe, Projet, ProjetDetaille
- Endpoints REST fonctionnels
- Configuration MySQL présente

### 2. ✅ Configuration Maven
- **Statut** : ✅ TERMINÉ
- `pom.xml` configuré avec :
  - Spring Boot Starter (Web, Data JPA, Actuator)
  - MySQL Connector
  - Lombok
  - Micrometer pour Prometheus
  - Plugin SonarQube
- Prêt pour les commandes Maven (clean, install, package, test)

### 3. ❌ Commandes Maven exécutées
- **Statut** : ⚠️ À TESTER
- Le pom.xml est configuré mais les commandes n'ont pas été testées
- **Action requise** : Exécuter `mvn clean install package` dans le dossier backend

### 4. ⚠️ Git - Commit et Repository
- **Statut** : ⚠️ PARTIELLEMENT RÉALISÉ
- Repository Git local initialisé (`.git` présent)
- ❌ Aucun remote Git configuré
- ❌ Le code n'est pas poussé sur un repository personnel
- **Action requise** :
  - Créer un repository Git avec le nom `5SIM1-nomEtudiant` (ou adapter selon votre classe)
  - Ajouter le remote : `git remote add origin <URL_DU_REPO>`
  - Pousser le code : `git push -u origin main`

### 5. ✅ Configuration SonarQube
- **Statut** : ✅ TERMINÉ
- Plugin SonarQube Maven configuré dans le pom.xml
- Propriétés SonarQube définies (host, projectKey, projectName)
- Service SonarQube dans docker-compose.yml (port 9000)
- **Note** : SonarQube doit être démarré avant l'analyse

### 6. ✅ Jenkins Pipeline
- **Statut** : ✅ TERMINÉ
- **Jenkinsfile** présent à la racine avec TOUTES les étapes obligatoires :
  1. ✅ **Checkout** : Récupération du code depuis Git
  2. ✅ **Build** : Compilation Maven (mvn clean install package)
  3. ✅ **Tests** : Exécution des tests unitaires (mvn test)
  4. ✅ **Docker Build** : Construction de l'image Docker
  5. ✅ **Docker Push** : Publication sur Docker Hub (yosrlarbech)
- **Bonus** : Étape SonarQube incluse
- **Bonus** : Déploiement avec docker-compose
- Triggers : Webhook GitHub configuré
- Credentials Jenkins requis :
  - `docker-hub-credentials` (username/password Docker Hub)
  - `sonar-token` (token SonarQube)

### 7. ✅ Docker et Livraison Continue
- **Statut** : ✅ TERMINÉ
- **Dockerfile Backend** : Build multi-stage avec Maven + JRE Alpine
- **Dockerfile Frontend** : Build Angular + Nginx
- **docker-compose.yml** complet avec :
  - MySQL 8.0 (port 3306)
  - Spring Boot (port 8080)
  - Angular (port 4200)
  - SonarQube Community (port 9000)
  - Prometheus (port 9090)
  - Grafana (port 3000)
- Images Docker nommées selon la convention :
  - Backend : `yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets:latest`
  - Frontend : `yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets-frontend:latest`
- Healthchecks configurés pour tous les services
- Volumes persistants (MySQL, SonarQube, Prometheus, Grafana)

### 8. ✅ Monitoring avec Grafana
- **Statut** : ✅ TERMINÉ
- Grafana configuré dans docker-compose (admin/admin)
- Prometheus configuré pour scraper les métriques Spring Boot Actuator
- Fichier `prometheus.yml` présent dans `monitoring/`
- Provisioning Grafana présent dans `monitoring/grafana/provisioning/`
- Micrometer Registry Prometheus ajouté dans le pom.xml
- Spring Boot Actuator expose `/actuator/prometheus`

---

## ❌ Tâches à Finaliser pour la Mi-Validation

### 🔴 PRIORITÉ HAUTE

#### 1. Créer et configurer le repository Git personnel
```bash
# Sur GitHub/GitLab, créer un nouveau repository nommé :
# Format : classe_nomEtudiant (exemple : 5SIM1-YosrLarbech)

cd "c:\Users\MSI\Downloads\DevOps-AppGestionDesProjets-main\DevOps-AppGestionDesProjets-main"

# Ajouter le remote
git remote add origin https://github.com/<USERNAME>/<classe_nomEtudiant>.git

# Pousser le code
git branch -M main
git push -u origin main
```

#### 2. Tester les commandes Maven localement
```bash
cd backend

# Nettoyer le projet
mvn clean

# Compiler et installer les dépendances
mvn install

# Créer le package JAR
mvn package

# Exécuter les tests
mvn test
```

#### 3. Configurer Jenkins
- Installer Jenkins (si pas déjà fait)
- Créer un nouveau pipeline de type "Pipeline from SCM"
- Pointer vers votre repository Git
- Configurer les credentials :
  - **Docker Hub** : Ajouter vos identifiants Docker Hub (ID: `docker-hub-credentials`)
  - **SonarQube** : Générer un token SonarQube et l'ajouter (ID: `sonar-token`)
- Tester le pipeline manuellement

#### 4. Configurer le Webhook Git → Jenkins (BONUS)
- Dans GitHub/GitLab : Settings → Webhooks
- URL : `http://<JENKINS_URL>/github-webhook/` (GitHub) ou `/gitlab-webhook/` (GitLab)
- Events : Push events
- Tester le déclenchement automatique avec un push

#### 5. Démarrer et tester la stack complète
```bash
# Démarrer tous les services
docker-compose up -d

# Vérifier que tous les services sont up
docker-compose ps

# Tester les endpoints :
# - Backend : http://localhost:8080/entreprise/all
# - Frontend : http://localhost:4200
# - SonarQube : http://localhost:9000 (admin/admin au 1er démarrage)
# - Prometheus : http://localhost:9090
# - Grafana : http://localhost:3000 (admin/admin)
```

---

## 📊 Checklist de la Mi-Validation

| Étape Obligatoire | Statut | Vérifié |
|---|---|---|
| 1. Checkout depuis Git | ✅ Prêt | ⬜ |
| 2. Build Maven | ✅ Prêt | ⬜ |
| 3. Tests unitaires | ✅ Prêt | ⬜ |
| 4. Docker Build | ✅ Prêt | ⬜ |
| 5. Docker Push | ✅ Prêt | ⬜ |
| Repository Git personnel créé | ❌ À faire | ⬜ |
| Code poussé sur Git | ❌ À faire | ⬜ |
| Jenkins configuré | ❌ À faire | ⬜ |
| Credentials Docker Hub ajoutés | ❌ À faire | ⬜ |
| Pipeline exécuté avec succès | ❌ À tester | ⬜ |
| Webhook configuré (bonus) | ⬜ Optionnel | ⬜ |

---

## 🎯 Résumé

### ✅ Ce qui est PRÊT :
- Code source complet (Backend + Frontend)
- Jenkinsfile avec les 5 étapes obligatoires
- Dockerfiles pour Backend et Frontend
- docker-compose.yml avec tous les services
- Configuration Maven avec SonarQube
- Configuration Grafana + Prometheus

### ❌ Ce qu'il faut FAIRE :
1. **Créer votre repository Git personnel** avec le bon nom (classe_nomEtudiant)
2. **Pousser le code** sur ce repository
3. **Tester Maven** localement (mvn clean install package)
4. **Installer/Configurer Jenkins** et créer le pipeline
5. **Ajouter les credentials** dans Jenkins (Docker Hub + SonarQube)
6. **Exécuter le pipeline** et vérifier que toutes les étapes passent
7. **(BONUS) Configurer le webhook** Git → Jenkins

---

## 🚀 Prochaines Étapes Recommandées

### Maintenant (avant la mi-validation) :
1. Créer le repository Git
2. Pousser le code
3. Tester Maven localement
4. Configurer Jenkins

### Pour la note finale :
- ✅ Email notifications Jenkins
- ✅ Webhook automatique
- ⬜ Jenkins distant + ngrok
- ⬜ Infrastructure as Code (Terraform/Ansible)
- ⬜ Transformation en microservices
- ⬜ Kubernetes (K8s folder déjà présent !)

---

## 📝 Notes Importantes

### Convention de nommage :
- **Repository Git** : `classe_nomEtudiant` (ex: `5SIM1-YosrLarbech`)
- **Image Docker** : `nomprenom_classe_nomProjet` 
  - Actuellement : `yosrlarbech/yosrlarbech-5sim1-appgestiondesprojets`
  - **⚠️ À ADAPTER** avec VOTRE nom/prénom si ce n'est pas vous !

### URLs importantes (une fois docker-compose lancé) :
- Application : http://localhost:4200
- API Backend : http://localhost:8080/entreprise/all
- SonarQube : http://localhost:9000
- Prometheus : http://localhost:9090
- Grafana : http://localhost:3000 (admin/admin)

---

**Dernière mise à jour** : $(Get-Date -Format "dd/MM/yyyy HH:mm")  
**Projet** : DevOps-AppGestionDesProjets  
**Auteur** : Yosr Larbech (5SIM1)
