# ☑️ CHECKLIST MI-VALIDATION JENKINS PIPELINE

## 📅 Date de validation : _________________

---

## AVANT LA VALIDATION (À FAIRE MAINTENANT)

### ☐ 1. Repository Git Personnel
- [ ] Repository créé sur GitHub/GitLab
- [ ] Nom correct : `classe_nomEtudiant` (ex: 5SIM1-YosrLarbech)
- [ ] Remote ajouté localement : `git remote add origin URL`
- [ ] Code poussé : `git push -u origin main`
- [ ] Vérifiable sur : ___________________________________

### ☐ 2. Jenkins Installé et Configuré
- [ ] Jenkins accessible (URL: ________________________)
- [ ] Plugins installés : Pipeline, Docker Pipeline, Git
- [ ] Credentials Docker Hub ajoutés (ID: `docker-hub-credentials`)
- [ ] Token SonarQube ajouté (ID: `sonar-token`)

### ☐ 3. Pipeline Jenkins Créé
- [ ] Nouveau pipeline créé dans Jenkins
- [ ] Type : Pipeline from SCM
- [ ] Repository Git configuré
- [ ] Script Path : `Jenkinsfile`
- [ ] Webhook configuré (optionnel)

### ☐ 4. Premier Build Réussi
- [ ] Build lancé manuellement ("Build Now")
- [ ] Toutes les étapes en VERT
- [ ] Capture d'écran du build réussie sauvegardée

---

## ÉTAPES OBLIGATOIRES DU PIPELINE (À VÉRIFIER)

### ☐ ÉTAPE 1 : Checkout
- [ ] Étape présente dans le Jenkinsfile
- [ ] Code récupéré depuis Git
- [ ] Branch correcte (main/master)
- [ ] Console output : "Checking out Revision..."

### ☐ ÉTAPE 2 : Build (Maven)
- [ ] Étape présente dans le Jenkinsfile
- [ ] Commandes Maven exécutées :
  - [ ] `mvn clean install`
  - [ ] `mvn package`
- [ ] JAR généré : `backend-1.0.0.jar`
- [ ] Console output : "BUILD SUCCESS"

### ☐ ÉTAPE 3 : Tests
- [ ] Étape présente dans le Jenkinsfile
- [ ] Commande `mvn test` exécutée
- [ ] Tests passés OU échec documenté (MySQL non dispo)
- [ ] Rapport JUnit généré

### ☐ ÉTAPE 4 : Docker Build
- [ ] Étape présente dans le Jenkinsfile
- [ ] Image Docker construite
- [ ] Nom correct : `nomprenom_classe_nomProjet`
- [ ] Tag : `latest` ET numéro de build
- [ ] Console output : "Successfully built..."

### ☐ ÉTAPE 5 : Docker Push
- [ ] Étape présente dans le Jenkinsfile
- [ ] Image poussée sur Docker Hub
- [ ] Connexion Docker Hub réussie
- [ ] Image visible sur hub.docker.com
- [ ] URL Docker Hub : ___________________________________

---

## BONUS (POINTS SUPPLÉMENTAIRES)

### ☐ Analyse SonarQube
- [ ] SonarQube démarré (docker-compose up -d sonarqube)
- [ ] Accessible sur http://localhost:9000
- [ ] Token généré et configuré dans Jenkins
- [ ] Analyse exécutée dans le pipeline
- [ ] Rapport disponible sur SonarQube

### ☐ Webhook Git → Jenkins
- [ ] Webhook configuré dans GitHub/GitLab
- [ ] URL webhook : `http://JENKINS_URL/github-webhook/`
- [ ] Push event activé
- [ ] Test du webhook réussi
- [ ] Build déclenché automatiquement après un push

### ☐ Déploiement Docker Compose
- [ ] Étape Deploy présente dans Jenkinsfile
- [ ] docker-compose.yml à jour
- [ ] Services démarrés automatiquement
- [ ] Application accessible :
  - [ ] Backend : http://localhost:8080/entreprise/all
  - [ ] Frontend : http://localhost:4200
  - [ ] Grafana : http://localhost:3000

### ☐ Monitoring Continu
- [ ] Grafana accessible
- [ ] Prometheus scraping actif
- [ ] Dashboard configuré
- [ ] Métriques Spring Boot visibles

---

## PREUVES À PRÉSENTER

### ☐ Captures d'écran Obligatoires
- [ ] 1. Repository Git avec le bon nom
- [ ] 2. Pipeline Jenkins avec les 5 étapes VERTES
- [ ] 3. Console output du build réussi
- [ ] 4. Image Docker Hub publiée

### ☐ Captures d'écran Bonus
- [ ] 5. Rapport SonarQube
- [ ] 6. Webhook GitHub configuré
- [ ] 7. Application en cours d'exécution
- [ ] 8. Dashboard Grafana

---

## VÉRIFICATIONS TECHNIQUES

### ☐ Convention de Nommage
- [ ] Repository Git : `classe_nomEtudiant` ✅
- [ ] Image Docker : `nomprenom_classe_nomProjet` ✅
- [ ] Exemple correct : `yosrlarbech-5sim1-appgestiondesprojets`

### ☐ Fichiers Requis Présents
- [ ] `Jenkinsfile` à la racine
- [ ] `docker-compose.yml` à la racine
- [ ] `backend/Dockerfile`
- [ ] `backend/pom.xml` avec plugin SonarQube
- [ ] `frontend/Dockerfile`
- [ ] `README.md` documenté

### ☐ Ports Accessibles
- [ ] 8080 : Spring Boot Backend
- [ ] 4200 : Angular Frontend
- [ ] 3306 : MySQL
- [ ] 9000 : SonarQube
- [ ] 9090 : Prometheus
- [ ] 3000 : Grafana

---

## TESTS FONCTIONNELS

### ☐ Tests Locaux (avant Jenkins)
- [ ] `mvn clean` : SUCCÈS
- [ ] `mvn install` : SUCCÈS
- [ ] `mvn package` : SUCCÈS
- [ ] JAR généré : `target/backend-1.0.0.jar`

### ☐ Tests Docker
- [ ] `docker-compose up -d` : SUCCÈS
- [ ] Tous les services UP
- [ ] `docker ps` : 6 conteneurs running
- [ ] Healthchecks OK

### ☐ Tests Endpoints
- [ ] GET http://localhost:8080/entreprise/all → `[]`
- [ ] GET http://localhost:8080/actuator/health → `{"status":"UP"}`
- [ ] GET http://localhost:8080/actuator/prometheus → Métriques
- [ ] GET http://localhost:4200 → Interface Angular

---

## DERNIÈRES VÉRIFICATIONS

### ☐ Documentation
- [ ] README.md à jour avec instructions
- [ ] Jenkinsfile commenté
- [ ] docker-compose.yml commenté
- [ ] Variables d'environnement documentées

### ☐ Nettoyage
- [ ] Pas de credentials en clair dans le code
- [ ] Fichiers .env.example fournis
- [ ] .gitignore configuré correctement
- [ ] Pas de fichiers temporaires dans Git

### ☐ Performance
- [ ] Build Jenkins < 10 minutes
- [ ] Image Docker < 100 MB (backend optimisé)
- [ ] Application démarre en < 2 minutes
- [ ] Pas d'erreurs dans les logs

---

## NOTES / PROBLÈMES RENCONTRÉS

```
________________________________________________________________________

________________________________________________________________________

________________________________________________________________________

________________________________________________________________________

________________________________________________________________________
```

---

## RÉSULTAT FINAL

| Critère | Statut | Points |
|---------|--------|--------|
| Repository Git | ☐ OK ☐ KO | /10 |
| Pipeline Jenkins (5 étapes) | ☐ OK ☐ KO | /50 |
| Docker Build | ☐ OK ☐ KO | /10 |
| Docker Push | ☐ OK ☐ KO | /10 |
| Exécution réussie | ☐ OK ☐ KO | /10 |
| Bonus (SonarQube/Webhook) | ☐ OK ☐ KO | /10 |
| **TOTAL** | | **/100** |

---

## SIGNATURE

**Étudiant** : _______________________________

**Date** : _______________________________

**Validation** : ☐ VALIDÉ  ☐ À REVOIR

**Commentaires** :
```
________________________________________________________________________

________________________________________________________________________

________________________________________________________________________
```

---

**Version** : 1.0  
**Dernière mise à jour** : 01/12/2024
