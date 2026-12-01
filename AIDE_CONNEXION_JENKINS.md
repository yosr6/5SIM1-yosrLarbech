# 🔐 AIDE CONNEXION JENKINS

**Problème** : Impossible d'ouvrir le compte Jenkins

---

## 🔍 DIAGNOSTIC

Jenkins ne répond pas actuellement sur http://localhost:8080

**Causes possibles** :
1. Jenkins n'est pas démarré
2. Jenkins est sur un autre port
3. Jenkins nécessite des identifiants que vous n'avez pas

---

## ✅ SOLUTION 1 : DÉMARRER JENKINS

### Méthode A : Via Services Windows

1. **Appuyez sur** `Win + R`
2. **Tapez** : `services.msc`
3. **Appuyez sur** Entrée
4. **Cherchez** "Jenkins" dans la liste
5. **Faites un clic droit** → **Démarrer**
6. **Attendez** 30 secondes
7. **Ouvrez** : http://localhost:8080

### Méthode B : Via PowerShell (Administrateur)

```powershell
# Ouvrez PowerShell en tant qu'Administrateur
net start jenkins
```

### Méthode C : Chercher Jenkins

```powershell
# Exécutez ce script
.\demarrer-jenkins.ps1
```

---

## 🔑 SOLUTION 2 : RÉCUPÉRER LES IDENTIFIANTS

### Si Jenkins demande un mot de passe initial

#### Option A : Mot de passe dans un fichier

**Chemin possible du fichier** :
```
C:\Users\[VotreName]\.jenkins\secrets\initialAdminPassword
C:\Program Files\Jenkins\secrets\initialAdminPassword
C:\Windows\System32\config\systemprofile\.jenkins\secrets\initialAdminPassword
```

**Ouvrez ce fichier avec Notepad** et copiez le mot de passe

#### Option B : Via PowerShell

```powershell
# Essayez ces chemins
Get-Content "C:\Users\$env:USERNAME\.jenkins\secrets\initialAdminPassword"
Get-Content "C:\Program Files\Jenkins\secrets\initialAdminPassword"
```

### Si Jenkins est déjà configuré

**Vous avez 2 options** :

#### Option 1 : Utiliser vos identifiants existants
- Username : [ce que vous avez créé lors de la première installation]
- Password : [votre mot de passe]

#### Option 2 : Réinitialiser le mot de passe

**Étapes** :
1. Arrêtez Jenkins
2. Allez dans le dossier Jenkins (ex: `C:\Users\USERNAME\.jenkins`)
3. Ouvrez le fichier `config.xml`
4. Trouvez la ligne `<useSecurity>true</useSecurity>`
5. Changez en `<useSecurity>false</useSecurity>`
6. Redémarrez Jenkins
7. Allez sur http://localhost:8080
8. Manage Jenkins → Security → Configure Global Security
9. Créez un nouveau compte
10. Réactivez la sécurité

---

## 🆕 SOLUTION 3 : INSTALLER JENKINS PROPREMENT

Si Jenkins n'est pas correctement installé ou configuré :

### Installation Simple avec Docker (RECOMMANDÉ)

```powershell
# Vérifiez si Docker fonctionne
docker --version

# Si Docker fonctionne, lancez Jenkins
docker run -d -p 8080:8080 -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  --name jenkins jenkins/jenkins:lts

# Attendez 30 secondes
Start-Sleep -Seconds 30

# Récupérez le mot de passe initial
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

**Copiez le mot de passe affiché** et utilisez-le pour vous connecter sur http://localhost:8080

### Installation Windows Classique

1. **Téléchargez** : https://www.jenkins.io/download/
2. **Téléchargez** le fichier MSI pour Windows
3. **Installez** en suivant l'assistant
4. **Choisissez** le port 8080
5. **Le mot de passe initial** sera affiché pendant l'installation
6. **Ouvrez** : http://localhost:8080

---

## 🔧 SOLUTION 4 : ALTERNATIVE SANS JENKINS

**Si vous ne pouvez pas faire fonctionner Jenkins**, vous pouvez :

### Exécuter les tâches manuellement

#### 1. Build Maven

```powershell
cd backend
mvn clean install package
```

#### 2. Lancer SonarQube (si Docker)

```powershell
docker compose up -d sonarqube
# Attendez 60 secondes
mvn sonar:sonar -Dsonar.projectKey=AppGestionDesProjets `
  -Dsonar.host.url=http://localhost:9000 `
  -Dsonar.token=VOTRE_TOKEN
```

#### 3. Build Docker

```powershell
docker build -t yosrlarbech/app:latest ./backend
```

#### 4. Push Docker Hub

```powershell
docker login
docker push yosrlarbech/app:latest
```

#### 5. Déployer l'application

```powershell
docker compose up -d
```

**MAIS** : Pour la mi-validation, Jenkins est préférable !

---

## 📞 VÉRIFICATIONS RAPIDES

### Vérifier si Jenkins tourne

```powershell
# Vérifier le port 8080
Test-NetConnection -ComputerName localhost -Port 8080

# Chercher le processus Jenkins
Get-Process | Where-Object { $_.ProcessName -like "*jenkins*" }

# Chercher le service Jenkins
Get-Service | Where-Object { $_.Name -like "*jenkins*" }
```

### Ports alternatifs

Essayez ces URLs :
- http://localhost:8080
- http://localhost:8081
- http://localhost:9090

---

## 🎯 RECOMMANDATION

### Option la plus simple : Jenkins dans Docker

**Si Docker fonctionne sur votre machine** :

```powershell
# 1. Lancez Jenkins
docker run -d -p 8080:8080 -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  --name jenkins jenkins/jenkins:lts

# 2. Attendez 30 secondes
Start-Sleep -Seconds 30

# 3. Récupérez le mot de passe
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

# 4. Ouvrez Jenkins
Start-Process "http://localhost:8080"
```

**Le mot de passe affiché est celui à utiliser pour la première connexion**

---

## 📋 CHECKLIST DÉPANNAGE

- [ ] Jenkins est-il installé ?
- [ ] Le service Jenkins est-il démarré ?
- [ ] Le port 8080 est-il accessible ?
- [ ] Ai-je un mot de passe initial ?
- [ ] Docker est-il disponible (alternative) ?

---

## 🆘 SI RIEN NE FONCTIONNE

**Contactez votre professeur ou utilisez un Jenkins en ligne** :

Alternatives :
- Jenkins hébergé en ligne
- Utiliser le Jenkins d'un camarade
- Exécuter les tâches manuellement et documenter

**Mais essayez d'abord les solutions ci-dessus !**

---

## 📧 RÉSUMÉ DES ACTIONS

1. ✅ **Essayez** de démarrer Jenkins via services.msc
2. ✅ **Cherchez** le mot de passe initial
3. ✅ **OU** : Installez Jenkins dans Docker
4. ✅ **Connectez-vous** sur http://localhost:8080

---

**🔧 BESOIN D'AIDE ? Exécutez : `.\demarrer-jenkins.ps1`**
