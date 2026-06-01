# Lab Report: CI/CD

## Github repo voor sample-app

Controleer of Git correct is ingesteld met `git config --global --list`. In mijn geval stond deze al goed ingesteld.
De andere zaken moet ik wel nog uitvoeren, zodat de repository goed is ingesteld.  
De sample-app repository link: `https://github.com/renzdb/cicd-sample-app`.
In het bestand sample-app.sh (<https://github.com/renzdb/cicd-sample-app/blob/main/sample-app.sh>) pas ik het volgende aan:

```bash
# -p toegevoegd
mkdir -p tempdir
mkdir -p tempdir/templates
mkdir -p tempdir/static
```

mkdir -p zorgt ervoor dat het commando idempotent uitgevoerd kan worden.

En iedere keer bij het builden van de pipeline liep het fout, omdat de docker container wordt aangemaakt en hierbij liep het fout. Ik heb dit opgelost door de docker container telkens van scratch te laten opbouwen, indien deze al bestaat:

```bash
# Verwijder oude container indien aanwezig
docker rm -f samplerunning 2>/dev/null || true
```

## Portainer

Gebruiker: admin  
Wachtwoord: Ziv$CW43qb@!"Mv

## Jenkins

Check Jenkins al gestart: `docker ps`
Start Jenkins container indien nodig: `docker start jenkins`

Sample app: `http://192.168.56.20:5050/`
Jenkins server: `http://192.168.56.20:8080`

Jenkins:  
gebruiker: admin  
wachtwoord: e14de44788864eaba76cc5b0c014a1bb

Indien je het wachtwoord niet meer weet, raadpleeg: `docker exec -it jenkins_server /bin/cat /var/jenkins_home/secrets/initialAdminPassword`.

-> IP adressen zoeken: `docker inspect -f '{{.Name}} - {{.NetworkSettings.IPAddress}}' $(docker ps -q)`
-> IP-adres **sampleapp** = `/samplerunning - 172.17.0.3` => `curl http://172.17.0.3:5050/`
-> IP-adres **jenkins_server** = `/jenkins_server - 172.17.0.2`

### Pipelines

- BuildSampleApp
  - Bouwt de sample app
- SampleAppPipeline
  - Bouwt de docker container samplerunning, sample app en test de sample app
- SampleAppPipeline_FullAutomation (nog niet afgewerkt)
  - Pipeline uitbreiding: git push voor sampleApp te builden en te testen
- TestSampleapp
  - Deze pipeline wordt automatisch uitgevoerd na de buildSampleApp en test of de sample app bereikbaar is.

![Jenkins overzicht pipelines](img\report1-img\Jenkins-overzicht-pipelines.png)

## SampleApp

![SampleApp bereikbaar en achtergrondkleur is veranderd](img\report1-img\sample-app-green-backgroundcolour.png)

## Jenkinsfile

```jenkins
pipeline {
    agent any
    triggers {
        pollSCM('H/5 * * * *')  // Controleert elke 5 seconden op nieuwe commits
    }

    stages {
        stage('Preparation') {
            catchError(buildResult: 'SUCCESS') {
                sh 'docker stop samplerunning || true'
                sh 'docker rm samplerunning || true'
            }
        }
        stage('Build Sample App') {
            steps {
                echo 'Building the sample app...'
                sh 'bash ./sample-app.sh'
            }
        }

        stage('Test Sample App') {
            steps {
                echo 'Testing the sample app...'
                sh '''
                    APP_IP=172.17.0.3
                    JENKINS_IP=172.17.0.2
                    sleep 5
                    curl http://$APP_IP:5050/ | grep "You are calling me from $JENKINS_IP"
                '''
            }
        }
    }
}
```

## Resources

[mkdir optie p info](https://superuser.com/questions/165157/what-does-the-p-flag-do-in-mkdir-p)
