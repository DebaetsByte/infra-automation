# Cheat sheets and checklists

- Student name: Renz De Baets
- GitHub repo: [Github Renz](https://github.com/HoGentTIN/infra-2526-renzdb.git)

## Basic commands

| Task                 | Command |
| :------------------- | :------ |
| Query IP address(es) | `ip a`  |

## Git workflow

Simple workflow for a personal project without other contributors:

| Task                                         | Command                   |
| :------------------------------------------- | :------------------------ |
| Current project status                       | `git status`              |
| Select files to be committed                 | `git add FILE...`         |
| Commit changes to local repository           | `git commit -m 'MESSAGE'` |
| Push local changes to remote repository      | `git push`                |
| Pull changes from remote repository to local | `git pull`                |

## Checklist network configuration

1. Is the IP address correct? `ip a`
2. Is the router/default gateway correct? `ip r -n`
3. Is a DNS-server available? `cat /etc/resolv.conf`

## Docker

| Task                                 | Command                                                                          |
| :----------------------------------- | :------------------------------------------------------------------------------- |
| Start docker container               | `docker start 'NAME'`                                                            |
| Stop docker container                | `docker stop 'NAME'`                                                             |
| Controleren welke containers draaien | `docker ps`                                                                      |
| Bekijken welke containers bestaan    | `docker ps -a`                                                                   |
| Container verwijderen                | `docker rm 'NAME'`                                                               |
| IP adres van container tonen         | `docker inspect -f '{{.Name}} - {{.NetworkSettings.IPAddress}}' $(docker ps -q)` |

## Ansible

| Task                                            | Command                                                   |
| :---------------------------------------------- | :-------------------------------------------------------- |
| control VM naar ansible map                     | `cd /vagrant/ansible`                                     |
| Ansible playbook uitvoeren                      | `ansible-playbook -i inventory.yml site.yml`              |
| Ansible playbook uitvoeren gelimiteerd tot host | `ansible-playbook -i inventory.yml --limit <VM> site.yml` |
| Router Ansible playbook uitvoeren               | `ansible-playbook -i inventory.yml router-config.yml`     |
| Installeren rollen                              | `ansible-galaxy install -r requirements.yml`              |
| Ansible check andere server bereikbaar?         | `ansible -i inventory.yml srv100 -m ping`                 |

## Database

| Task                 | Command           |
| :------------------- | :---------------- |
| Inloggen op databank | `sudo mysql`      |
| Databanken tonen     | `show databases;` |

## SSH key in vmlab

| Task                                          | Command                                                                         |
| :-------------------------------------------- | :------------------------------------------------------------------------------ |
| vagrant ssh sleutel kopiëren naar ssh bestand | `cp /vagrant/.vagrant/machines/srv003/virtualbox/private_key ~/.ssh/srv003_key` |
| bestand permissies aanpassen (user: r+w)      | `chmod 600 ~/.ssh/srv003_key`                                                   |

## Kubernetes

| Task                                   | Command                                                                       |
| :------------------------------------- | :---------------------------------------------------------------------------- |
| Poort openzetten naar buiten           | `kubectl expose deployment/kubernetes-bootcamp --type="NodePort" --port 8080` |
| Alle Kubernetes resources verwijderen  | `kubectl delete all --all`                                                    |
| Uitleg wat deployment/pod/service doet | `kubectl explain <deployment/pod/service>`                                    |
| Proxy openzetten                       | `kubectl proxy`                                                               |

### Minikube

| Task                                            | Command                         |
| :---------------------------------------------- | :------------------------------ |
| minikube opstarten                              | `minikube start`                |
| minikube actieve pods                           | `minikube kubectl -- get po -A` |
| Pauzeren zonder impact op deployed applications | `minikube pause`                |
| Uit pauze halen                                 | `minikube unpause`              |
| Verwijder minikube VM                           | `minikube delete`               |
| Stop minikube                                   | `minikube stop`                 |

### Nodes

| Task           | Command             |
| :------------- | :------------------ |
| Nodes bekijken | `kubectl get nodes` |

### Deployment

| Task                                           | Command                                |
| :--------------------------------------------- | :------------------------------------- |
| Bekijk alles dat draait op Kubernetes clusters | `kubectl get all`                      |
| Bijna real-time overzicht (werkt niet)         | `watch -n1 kubectl get all`            |
| Events bekijken (soort logs)                   | `kubectl get events`                   |
| Config bekijken                                | `kubectl config view`                  |
| Deployment verwijderen in cluster              | `kubectl delete deployment hello-node` |

### Service

| Task                           | Command                                                                |
| :----------------------------- | :--------------------------------------------------------------------- |
| Service creëren                | `kubectl expose deployment hello-node --type=LoadBalancer --port=8080` |
| Service bekijken               | `kubectl get services` OF `kubectl get svc`                            |
| Pods + services bekijken       | `kubectl get pod,svc -n kube-system`                                   |
| Service verwijderen in cluster | `kubectl delete service hello-node`                                    |

### Pods

| Task                | Command                        |
| :------------------ | :----------------------------- |
| Pods meest gebruikt | `kubectl top pods`             |
| Pod verwijderen     | `kubectl delete pod <podnaam>` |

### Labels

| Task                                   | Command                                                 |
| :------------------------------------- | :------------------------------------------------------ |
| Pods oplijsten van specifiek label     | `kubectl get pods -l <app=kubernetes-bootcamp>`         |
| Pods oplijsten van meerdere labels     | `kubectl get pods -l 'env in (development,acceptance)'` |
| Services oplijsten van specifiek label | `kubectl get service -l <LABEL>`                        |
| Pod labelen                            | `kubectl label pods "$POD_NAME" <LABEL>`                |
| Pod label wijzigen                     | `kubectl label pods "$POD_NAME" <LABEL> --overwrite`    |
| Service/pod vewijderen volgens label   | `kubectl delete <service/pod> -l <LABEL>`               |
| Labels bij pods bekijken               | `kubectl get pods --show-labels`                        |
| Label verwijderen van een pod          | `kubectl label pod <podnaam> application_type-`         |

### Replica's

| Task                           | Command                                                      |
| :----------------------------- | :----------------------------------------------------------- |
| Replica's bekijken             | `kubectl get rs`                                             |
| Replica's maken van deployment | `kubectl scale deployments/kubernetes-bootcamp --replicas=4` |

### Manifest files

| Verandering aanbrengen aan bestaande Kubernetes object | `kubectl apply -f <manifest-file.yml>` |

### Addons minikube

| Task                                             | Command                                  |
| :----------------------------------------------- | :--------------------------------------- |
| Addons bekijken voor minikube (enabled/disabled) | `minikube addons list`                   |
| Addon inschakelen                                | `minikube addons enable metrics-server`  |
| Addon uitschakelen                               | `minikube addons disable metrics-server` |

### Update

| Task                    | Command                                                                                                            |
| :---------------------- | :----------------------------------------------------------------------------------------------------------------- |
| Update                  | `kubectl set image deployments/kubernetes-bootcamp kubernetes-bootcamp=docker.io/jocatalin/kubernetes-bootcamp:v2` |
| Verifieer update        | `kubectl rollout status deployments/kubernetes-bootcamp`                                                           |
| OF bekijk via pods info | `kubectl describe pods`                                                                                            |
| Rollback                | `kubectl rollout undo deployments/kubernetes-bootcamp`                                                             |

### Troubleshooting

| Task                                   | Command                                                  |
| :------------------------------------- | :------------------------------------------------------- |
| Logs van node bekijken                 | `kubectl logs hello-node-6c9b5f4b59-pn9pc`               |
| Lijst resources op                     | `kubectl get <pods / deployment>`                        |
| Toon gedatilleerde info                | `kubectl describe <pods / deployment / services>/<NAAM>` |
| Voer een commando uit in container pod | `kubectl exec <POD_NAAM> <COMMANDO>`                     |
| Voorbeeld bash sessie openen           | `kubectl exec -ti $POD_NAME -- bash`                     |
