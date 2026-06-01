# Lab Report: Kubernetes

## Set up lab

```PowerShell
winget install Kubernetes.minikube

minikube config set driver virtualbox

minikube start
minikube kubectl -- get po -A

# addons volgens infra cursus
minikube addons enable metrics-server
minikube addons enable dashboard

minikube dashboard

winget install -e --id Kubernetes.kubectl
```

### Service creëeren

```PowerShell
# hello-node
kubectl create deployment hello-node --image=registry.k8s.io/e2e-test-images/agnhost:2.53 -- /agnhost netexec --http-port=8080
kubectl get deployments
kubectl get pods
kubectl get events
kubectl config view

PS C:\Users\renzd\.kube> kubectl logs hello-node-6c9b5f4b59-v28rm
I1119 14:27:54.937205       1 log.go:245] Started HTTP server on port 8080
I1119 14:27:54.938899       1 log.go:245] Started UDP server on port  8081
PS C:\Users\renzd\.kube> kubectl expose deployment hello-node --type=LoadBalancer --port=8080
service/hello-node exposed
PS C:\Users\renzd\.kube> kubectl get services
NAME         TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
hello-node   LoadBalancer   10.100.41.165   <pending>     8080:30325/TCP   2m17s
kubernetes   ClusterIP      10.96.0.1       <none>        443/TCP          3h30m
PS C:\Users\renzd\.kube> minikube service hello-node
┌───────────┬────────────┬─────────────┬─────────────────────────────┐
│ NAMESPACE │    NAME    │ TARGET PORT │             URL             │
├───────────┼────────────┼─────────────┼─────────────────────────────┤
│ default   │ hello-node │ 8080        │ http://192.168.59.100:30417 │
└───────────┴────────────┴─────────────┴─────────────────────────────┘
🎉  Opening service default/hello-node in default browser...
PS C:\Users\renzd\.kube> minikube addons list
┌─────────────────────────────┬──────────┬────────────┬────────────────────────────────────────┐
│         ADDON NAME          │ PROFILE  │   STATUS   │               MAINTAINER               │
├─────────────────────────────┼──────────┼────────────┼────────────────────────────────────────┤
│ ambassador                  │ minikube │ disabled   │ 3rd party (Ambassador)                 │
│ amd-gpu-device-plugin       │ minikube │ disabled   │ 3rd party (AMD)                        │
│ auto-pause                  │ minikube │ disabled   │ minikube                               │
│ cloud-spanner               │ minikube │ disabled   │ Google                                 │
│ csi-hostpath-driver         │ minikube │ disabled   │ Kubernetes                             │
│ dashboard                   │ minikube │ enabled ✅ │ Kubernetes                             │
│ default-storageclass        │ minikube │ enabled ✅ │ Kubernetes                             │
│ efk                         │ minikube │ disabled   │ 3rd party (Elastic)                    │
│ freshpod                    │ minikube │ disabled   │ Google                                 │
│ gcp-auth                    │ minikube │ disabled   │ Google                                 │
│ gvisor                      │ minikube │ disabled   │ minikube                               │
│ headlamp                    │ minikube │ disabled   │ 3rd party (kinvolk.io)                 │
│ inaccel                     │ minikube │ disabled   │ 3rd party (InAccel [info@inaccel.com]) │
│ ingress                     │ minikube │ disabled   │ Kubernetes                             │
│ ingress-dns                 │ minikube │ disabled   │ minikube                               │
│ inspektor-gadget            │ minikube │ disabled   │ 3rd party (inspektor-gadget.io)        │
│ istio                       │ minikube │ disabled   │ 3rd party (Istio)                      │
│ istio-provisioner           │ minikube │ disabled   │ 3rd party (Istio)                      │
│ kong                        │ minikube │ disabled   │ 3rd party (Kong HQ)                    │
│ kubeflow                    │ minikube │ disabled   │ 3rd party                              │
│ kubetail                    │ minikube │ disabled   │ 3rd party (kubetail.com)               │
│ kubevirt                    │ minikube │ disabled   │ 3rd party (KubeVirt)                   │
│ logviewer                   │ minikube │ disabled   │ 3rd party (unknown)                    │
│ metallb                     │ minikube │ disabled   │ 3rd party (MetalLB)                    │
│ metrics-server              │ minikube │ enabled ✅ │ Kubernetes                             │
│ nvidia-device-plugin        │ minikube │ disabled   │ 3rd party (NVIDIA)                     │
│ nvidia-driver-installer     │ minikube │ disabled   │ 3rd party (NVIDIA)                     │
│ nvidia-gpu-device-plugin    │ minikube │ disabled   │ 3rd party (NVIDIA)                     │
│ olm                         │ minikube │ disabled   │ 3rd party (Operator Framework)         │
│ pod-security-policy         │ minikube │ disabled   │ 3rd party (unknown)                    │
│ portainer                   │ minikube │ disabled   │ 3rd party (Portainer.io)               │
│ registry                    │ minikube │ disabled   │ minikube                               │
│ registry-aliases            │ minikube │ disabled   │ 3rd party (unknown)                    │
│ registry-creds              │ minikube │ disabled   │ 3rd party (UPMC Enterprises)           │
│ storage-provisioner         │ minikube │ enabled ✅ │ minikube                               │
│ storage-provisioner-gluster │ minikube │ disabled   │ 3rd party (Gluster)                    │
│ storage-provisioner-rancher │ minikube │ disabled   │ 3rd party (Rancher)                    │
│ volcano                     │ minikube │ disabled   │ third-party (volcano)                  │
│ volumesnapshots             │ minikube │ disabled   │ Kubernetes                             │
│ yakd                        │ minikube │ disabled   │ 3rd party (marcnuri.com)               │
└─────────────────────────────┴──────────┴────────────┴────────────────────────────────────────┘
PS C:\Users\renzd\.kube> kubectl get pod,svc -n kube-system
NAME                                   READY   STATUS    RESTARTS        AGE
pod/coredns-66bc5c9577-rdm5m           1/1     Running   0               3h37m
pod/etcd-minikube                      1/1     Running   0               3h37m
pod/kube-apiserver-minikube            1/1     Running   0               3h37m
pod/kube-controller-manager-minikube   1/1     Running   0               3h37m
pod/kube-proxy-jxghf                   1/1     Running   0               3h37m
pod/kube-scheduler-minikube            1/1     Running   0               3h37m
pod/metrics-server-85b7d694d7-vb9d8    1/1     Running   2 (21m ago)     3h35m
pod/storage-provisioner                1/1     Running   1 (3h37m ago)   3h37m

NAME                     TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)                  AGE
service/kube-dns         ClusterIP   10.96.0.10       <none>        53/UDP,53/TCP,9153/TCP   3h37m
service/metrics-server   ClusterIP   10.105.189.208   <none>        443/TCP                  3h35m
PS C:\Users\renzd\.kube> kubectl top pods
NAME                          CPU(cores)   MEMORY(bytes)
hello-node-6c9b5f4b59-pn9pc   1m           5Mi
PS C:\Users\renzd\.kube> minikube kubectl -- get po -A
NAMESPACE              NAME                                         READY   STATUS    RESTARTS        AGE
default                hello-node-6c9b5f4b59-pn9pc                  1/1     Running   0               72m
kube-system            coredns-66bc5c9577-rdm5m                     1/1     Running   0               3h45m
kube-system            etcd-minikube                                1/1     Running   0               3h45m
kube-system            kube-apiserver-minikube                      1/1     Running   0               3h45m
kube-system            kube-controller-manager-minikube             1/1     Running   0               3h45m
kube-system            kube-proxy-jxghf                             1/1     Running   0               3h45m
kube-system            kube-scheduler-minikube                      1/1     Running   0               3h45m
kube-system            metrics-server-85b7d694d7-vb9d8              1/1     Running   2 (29m ago)     3h43m
kube-system            storage-provisioner                          1/1     Running   1 (3h45m ago)   3h45m
kubernetes-dashboard   dashboard-metrics-scraper-77bf4d6c4c-gzrwt   1/1     Running   0               3h42m
kubernetes-dashboard   kubernetes-dashboard-855c9754f9-96rp7        1/1     Running   0               3h42m
```

## 4.2 Basis operaties

### 4.2.1 Hello world!

```PowerShell
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl create deployment kubernetes-bootcamp --image=gcr.io/google-samples/kubernetes-bootcamp:v1
deployment.apps/kubernetes-bootcamp created
PS C:\Users\renzd\> kubectl get deployments
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
hello-node            1/1     1            1           14m
kubernetes-bootcamp   1/1     1            1           2m49s
# Er draaien 2 deployments, omdat ze eerder vroegen om hello-node ook op te spinnen. Maar nu spreken ze dat er maar 1 mag draaien???

# In andere terminal
PS C:\Users\renzd\> kubectl proxy
Starting to serve on 127.0.0.1:8001

# Terug naar vorige terminal
PS C:\Users\renzd> curl http://localhost:8001/version


StatusCode        : 200
StatusDescription : OK
Content           : {
                      "major": "1",
                      "minor": "34",
                      "emulationMajor": "1",
                      "emulationMinor": "34",
                      "minCompatibilityMajor": "1",
                      "minCompatibilityMinor": "33",
                      "gitVersion": "v1.34.0",
                      "gitCommit": "f28b4c...
RawContent        : HTTP/1.1 200 OK
                    Audit-Id: f7928c01-5ffd-46a8-a3fc-796f55967994
                    X-Kubernetes-Pf-Flowschema-Uid: d2f7340a-bb53-43e7-81e7-73a4efcb38cb
                    X-Kubernetes-Pf-Prioritylevel-Uid: 11e92104-1b06-4cea-8c16-ebbde8...
Forms             : {}
Headers           : {[Audit-Id, f7928c01-5ffd-46a8-a3fc-796f55967994], [X-Kubernetes-Pf-Flowschema-Uid, d2f7340a-bb53-43e7-81e7-73a4efcb38cb], [X-Kubernetes-Pf-Prioritylevel-Uid, 11e92104-1b06-4cea-8c16-ebbde
                    8b15d0e], [Content-Length, 379]...}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 379
```

Dit werkt niet, omdat het voor bash is bestemt. Dus gaan we dat moeten omzetten zodat het werkt op Windows terminal.

```shell
# bash
export POD_NAME=$(kubectl get pods -o go-template --template '{{range .items}}{{.metadata.name}}{{"\n"}}{{end}}')
echo Name of the Pod: $POD_NAME
# wordt voor PowerShell
$POD_NAME = kubectl get pods -o go-template --template "{{range .items}}{{.metadata.name}}`n{{end}}"
Write-Host "Name of the Pod: $POD_NAME"
```

Dus we gaan verder:

```PowerShell
PS C:\Users\renzd> $POD_NAME = kubectl get pods -o go-template --template "{{range .items}}{{.metadata.name}}`n{{end}}"
PS C:\Users\renzd> Write-Host "Name of the Pod: $POD_NAME"
Name of the Pod: kubernetes-bootcamp-658f6cbd58-4wn86
PS C:\Users\renzd> curl http://localhost:8001/api/v1/namespaces/default/pods/"$POD_NAME":8080/proxy/


StatusCode        : 200
StatusDescription : OK
Content           : Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6cbd58-4wn86 | v=1

RawContent        : HTTP/1.1 200 OK
                    Audit-Id: 52882296-4ac6-4d47-b462-261e7846f0f3
                    Transfer-Encoding: chunked
                    Cache-Control: no-cache, private
                    Content-Type: text/plain
                    Date: Wed, 26 Nov 2025 10:47:27 GMT

                    Hello Ku...
Forms             : {}
Headers           : {[Audit-Id, 52882296-4ac6-4d47-b462-261e7846f0f3], [Transfer-Encoding, chunked], [Cache-Control, no-cache, private], [Content-Type, text/plain]...}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 84
```

Troubleshooting commando's:

```powershell
PS C:\Users\renzd> kubectl get pods
NAME                                   READY   STATUS    RESTARTS   AGE
kubernetes-bootcamp-658f6cbd58-4wn86   1/1     Running   0          48m
PS C:\Users\renzd> kubectl describe pods
Name:             kubernetes-bootcamp-658f6cbd58-4wn86
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 11:20:08 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=658f6cbd58
Annotations:      <none>
Status:           Running
IP:               10.244.0.12
IPs:
  IP:           10.244.0.12
Controlled By:  ReplicaSet/kubernetes-bootcamp-658f6cbd58
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://332885bcfa1447000818aada1c68a3bd3bdaecb010f5d7d0d7c8ba68824d88f4
    Image:          gcr.io/google-samples/kubernetes-bootcamp:v1
    Image ID:       docker-pullable://gcr.io/google-samples/kubernetes-bootcamp@sha256:0d6b8ee63bb57c5f5b6156f446b3bc3b3c143d233037f3a2f00e279c8fcc64af
    Port:           <none>
    Host Port:      <none>
    State:          Running
      Started:      Wed, 26 Nov 2025 11:20:40 +0100
    Ready:          True
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-n6f28 (ro)
Conditions:
  Type                        Status
  PodReadyToStartContainers   True
  Initialized                 True
  Ready                       True
  ContainersReady             True
  PodScheduled                True
Volumes:
  kube-api-access-n6f28:
    Type:                    Projected (a volume that contains injected data from multiple sources)
    TokenExpirationSeconds:  3607
    ConfigMapName:           kube-root-ca.crt
    Optional:                false
    DownwardAPI:             true
QoS Class:                   BestEffort
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type    Reason     Age   From               Message
  ----    ------     ----  ----               -------
  Normal  Scheduled  48m   default-scheduler  Successfully assigned default/kubernetes-bootcamp-658f6cbd58-4wn86 to minikube
  Normal  Pulling    48m   kubelet            Pulling image "gcr.io/google-samples/kubernetes-bootcamp:v1"
  Normal  Pulled     47m   kubelet            Successfully pulled image "gcr.io/google-samples/kubernetes-bootcamp:v1" in 29.568s (29.568s including waiting). Image size: 211336459 bytes.
  Normal  Created    47m   kubelet            Created container: kubernetes-bootcamp
  Normal  Started    47m   kubelet            Started container kubernetes-bootcamp
```

Service maken:

```Powershell
PS C:\Users\renzd> kubectl expose deployment/kubernetes-bootcamp --type="NodePort" --port 8080
service/kubernetes-bootcamp exposed
PS C:\Users\renzd> kubectl describe services/kubernetes-bootcamp
Name:                     kubernetes-bootcamp
Namespace:                default
Labels:                   app=kubernetes-bootcamp
Annotations:              <none>
Selector:                 app=kubernetes-bootcamp
Type:                     NodePort
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.110.117.242
IPs:                      10.110.117.242
Port:                     <unset>  8080/TCP
TargetPort:               8080/TCP
NodePort:                 <unset>  32370/TCP
Endpoints:                10.244.0.12:8080
Session Affinity:         None
External Traffic Policy:  Cluster
Internal Traffic Policy:  Cluster
Events:                   <none>
PS C:\Users\renzd> $NODE_PORT = kubectl get service kubernetes-bootcamp -o "go-template={{(index .spec.ports 0).nodePort}}"
PS C:\Users\renzd> Write-Host "NODE_PORT=$NODE_PORT"
NODE_PORT=32370
PS C:\Users\renzd> curl http://"$(minikube ip):$NODE_PORT"


StatusCode        : 200
StatusDescription : OK
Content           : Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6cbd58-4wn86 | v=1

RawContent        : HTTP/1.1 200 OK
                    Connection: keep-alive
                    Transfer-Encoding: chunked
                    Content-Type: text/plain
                    Date: Wed, 26 Nov 2025 11:25:32 GMT

                    Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6...
Forms             : {}
Headers           : {[Connection, keep-alive], [Transfer-Encoding, chunked], [Content-Type, text/plain], [Date, Wed, 26 Nov 2025 11:25:32 GMT]}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 84
```

Labels gebruiken:

```PowerShell
PS C:\Users\renzd> kubectl describe deployment
Name:                   kubernetes-bootcamp
Namespace:              default
CreationTimestamp:      Wed, 26 Nov 2025 11:20:08 +0100
Labels:                 app=kubernetes-bootcamp
Annotations:            deployment.kubernetes.io/revision: 1
Selector:               app=kubernetes-bootcamp
Replicas:               1 desired | 1 updated | 1 total | 1 available | 0 unavailable
StrategyType:           RollingUpdate
MinReadySeconds:        0
RollingUpdateStrategy:  25% max unavailable, 25% max surge
Pod Template:
  Labels:  app=kubernetes-bootcamp
  Containers:
   kubernetes-bootcamp:
    Image:         gcr.io/google-samples/kubernetes-bootcamp:v1
    Port:          <none>
    Host Port:     <none>
    Environment:   <none>
    Mounts:        <none>
  Volumes:         <none>
  Node-Selectors:  <none>
  Tolerations:     <none>
Conditions:
  Type           Status  Reason
  ----           ------  ------
  Available      True    MinimumReplicasAvailable
  Progressing    True    NewReplicaSetAvailable
OldReplicaSets:  <none>
NewReplicaSet:   kubernetes-bootcamp-658f6cbd58 (1/1 replicas created)
Events:          <none>
PS C:\Users\renzd> kubectl get pods -l app=kubernetes-bootcamp
NAME                                   READY   STATUS    RESTARTS   AGE
kubernetes-bootcamp-658f6cbd58-4wn86   1/1     Running   0          69m
PS C:\Users\renzd> kubectl get services -l app=kubernetes-bootcamp
NAME                  TYPE       CLUSTER-IP       EXTERNAL-IP   PORT(S)          AGE
kubernetes-bootcamp   NodePort   10.110.117.242   <none>        8080:32370/TCP   12m

PS C:\Users\renzd> $POD_NAME = kubectl get pods -o go-template --template "{{range .items}}{{.metadata.name}}{{'\n'}}{{end}}"
PS C:\Users\renzd> Write-Host "Name of the Pod: $POD_NAME"
Name of the Pod: kubernetes-bootcamp-658f6cbd58-4wn86
PS C:\Users\renzd> kubectl label pods "$POD_NAME" version=v1
pod/kubernetes-bootcamp-658f6cbd58-4wn86 labeled
PS C:\Users\renzd> kubectl describe pods "$POD_NAME"
Name:             kubernetes-bootcamp-658f6cbd58-4wn86
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 11:20:08 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=658f6cbd58
                  version=v1
Annotations:      <none>
Status:           Running
IP:               10.244.0.12
IPs:
  IP:           10.244.0.12
Controlled By:  ReplicaSet/kubernetes-bootcamp-658f6cbd58
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://332885bcfa1447000818aada1c68a3bd3bdaecb010f5d7d0d7c8ba68824d88f4
    Image:          gcr.io/google-samples/kubernetes-bootcamp:v1
    Image ID:       docker-pullable://gcr.io/google-samples/kubernetes-bootcamp@sha256:0d6b8ee63bb57c5f5b6156f446b3bc3b3c143d233037f3a2f00e279c8fcc64af
    Port:           <none>
    Host Port:      <none>
    State:          Running
      Started:      Wed, 26 Nov 2025 11:20:40 +0100
    Ready:          True
    Restart Count:  0
    Environment:    <none>
    Mounts:
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-n6f28 (ro)
Conditions:
  Type                        Status
  PodReadyToStartContainers   True
  Initialized                 True
  Ready                       True
  ContainersReady             True
  PodScheduled                True
Volumes:
  kube-api-access-n6f28:
    Type:                    Projected (a volume that contains injected data from multiple sources)
    TokenExpirationSeconds:  3607
    ConfigMapName:           kube-root-ca.crt
    Optional:                false
    DownwardAPI:             true
QoS Class:                   BestEffort
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:                      <none>
PS C:\Users\renzd> kubectl get pods -l version=v1
NAME                                   READY   STATUS    RESTARTS   AGE
kubernetes-bootcamp-658f6cbd58-4wn86   1/1     Running   0          82m
```

Service verwijderen:

```PowerShell
PS C:\Users\renzd> kubectl delete service -l app=kubernetes-bootcamp
service "kubernetes-bootcamp" deleted from default namespace
PS C:\Users\renzd> kubectl get services
NAME         TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
kubernetes   ClusterIP   10.96.0.1    <none>        443/TCP   7d
PS C:\Users\renzd> curl http://"$(minikube ip):$NODE_PORT"
curl : Kan geen verbinding met de externe server maken
At line:1 char:1
+ curl http://"$(minikube ip):$NODE_PORT"
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidOperation: (System.Net.HttpWebRequest:HttpWebRequest) [Invoke-WebRequest], WebException
    + FullyQualifiedErrorId : WebCmdletWebResponseException,Microsoft.PowerShell.Commands.InvokeWebRequestCommand
# Dit betekent dat de server niet meer extern bereikbaar is
# Maar wel nog draait (intern bereikbaar)
PS C:\Users\renzd> kubectl exec -ti $POD_NAME -- curl http://localhost:8080
Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6cbd58-4wn86 | v=1
```

Scalen van app:

```PowerShell
# Service extern bereikbaar
PS C:\Users\renzd> kubectl expose deployment/kubernetes-bootcamp --type="LoadBalancer" --port 8080
service/kubernetes-bootcamp exposed
PS C:\Users\renzd> kubectl get deployments
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
kubernetes-bootcamp   1/1     1            1           96m
PS C:\Users\renzd> kubectl get rs
NAME                             DESIRED   CURRENT   READY   AGE
kubernetes-bootcamp-658f6cbd58   1         1         1       97m
# 4 replica's maken
PS C:\Users\renzd> kubectl scale deployments/kubernetes-bootcamp --replicas=4
deployment.apps/kubernetes-bootcamp scaled
PS C:\Users\renzd> kubectl get deployments
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
kubernetes-bootcamp   4/4     4            4           98m
# Replica's bekijken
PS C:\Users\renzd> kubectl get pods -o wide
NAME                                   READY   STATUS    RESTARTS   AGE    IP            NODE       NOMINATED NODE   READINESS GATES
kubernetes-bootcamp-658f6cbd58-4wn86   1/1     Running   0          100m   10.244.0.12   minikube   <none>           <none>
kubernetes-bootcamp-658f6cbd58-8rxlv   1/1     Running   0          95s    10.244.0.15   minikube   <none>           <none>
kubernetes-bootcamp-658f6cbd58-km84c   1/1     Running   0          95s    10.244.0.14   minikube   <none>           <none>
kubernetes-bootcamp-658f6cbd58-lg8n2   1/1     Running   0          95s    10.244.0.13   minikube   <none>           <none>
PS C:\Users\renzd> kubectl describe deployments/kubernetes-bootcamp
Name:                   kubernetes-bootcamp
Namespace:              default
CreationTimestamp:      Wed, 26 Nov 2025 11:20:08 +0100
Labels:                 app=kubernetes-bootcamp
Annotations:            deployment.kubernetes.io/revision: 1
Selector:               app=kubernetes-bootcamp
Replicas:               4 desired | 4 updated | 4 total | 4 available | 0 unavailable
StrategyType:           RollingUpdate
MinReadySeconds:        0
RollingUpdateStrategy:  25% max unavailable, 25% max surge
Pod Template:
  Labels:  app=kubernetes-bootcamp
  Containers:
   kubernetes-bootcamp:
    Image:         gcr.io/google-samples/kubernetes-bootcamp:v1
    Port:          <none>
    Host Port:     <none>
    Environment:   <none>
    Mounts:        <none>
  Volumes:         <none>
  Node-Selectors:  <none>
  Tolerations:     <none>
Conditions:
  Type           Status  Reason
  ----           ------  ------
  Progressing    True    NewReplicaSetAvailable
  Available      True    MinimumReplicasAvailable
OldReplicaSets:  <none>
NewReplicaSet:   kubernetes-bootcamp-658f6cbd58 (4/4 replicas created)
Events:
  Type    Reason             Age   From                   Message
  ----    ------             ----  ----                   -------
  Normal  ScalingReplicaSet  105s  deployment-controller  Scaled up replica set kubernetes-bootcamp-658f6cbd58 from 1 to 4
PS C:\Users\renzd> kubectl describe services/kubernetes-bootcamp
Name:                     kubernetes-bootcamp
Namespace:                default
Labels:                   app=kubernetes-bootcamp
Annotations:              <none>
Selector:                 app=kubernetes-bootcamp
Type:                     LoadBalancer
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.110.165.112
IPs:                      10.110.165.112
Port:                     <unset>  8080/TCP
TargetPort:               8080/TCP
NodePort:                 <unset>  31535/TCP
Endpoints:                10.244.0.12:8080,10.244.0.13:8080,10.244.0.15:8080 + 1 more...
Session Affinity:         None
External Traffic Policy:  Cluster
Internal Traffic Policy:  Cluster
Events:                   <none>
PS C:\Users\renzd> $NODE_PORT = kubectl get service kubernetes-bootcamp -o "go-template={{(index .spec.ports 0).nodePort}}"
PS C:\Users\renzd> Write-Host "NODE_PORT=$NODE_PORT"
NODE_PORT=31535
# Telkens dit uitgevoerd wordt, wordt er andere pod aangesproken (daarom 2 keer uitgevoerd):
PS C:\Users\renzd> curl http://"$(minikube ip):$NODE_PORT"


StatusCode        : 200
StatusDescription : OK
Content           : Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6cbd58-km84c | v=1

RawContent        : HTTP/1.1 200 OK
                    Connection: keep-alive
                    Transfer-Encoding: chunked
                    Content-Type: text/plain
                    Date: Wed, 26 Nov 2025 12:02:28 GMT

                    Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6...
Forms             : {}
Headers           : {[Connection, keep-alive], [Transfer-Encoding, chunked], [Content-Type, text/plain], [Date, Wed, 26 Nov 2025 12:02:28 GMT]}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 84
PS C:\Users\renzd> curl http://"$(minikube ip):$NODE_PORT"


StatusCode        : 200
StatusDescription : OK
Content           : Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6cbd58-lg8n2 | v=1

RawContent        : HTTP/1.1 200 OK
                    Connection: keep-alive
                    Transfer-Encoding: chunked
                    Content-Type: text/plain
                    Date: Wed, 26 Nov 2025 12:05:20 GMT

                    Hello Kubernetes bootcamp! | Running on: kubernetes-bootcamp-658f6...
Forms             : {}
Headers           : {[Connection, keep-alive], [Transfer-Encoding, chunked], [Content-Type, text/plain], [Date, Wed, 26 Nov 2025 12:05:20 GMT]}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 84

# Scale 2 replica's
PS C:\Users\renzd> kubectl scale deployments/kubernetes-bootcamp --replicas=2
deployment.apps/kubernetes-bootcamp scaled
PS C:\Users\renzd> kubectl get deployments
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
kubernetes-bootcamp   2/2     2            2           108m
PS C:\Users\renzd> kubectl get pods -o wide
NAME                                   READY   STATUS    RESTARTS   AGE     IP            NODE       NOMINATED NODE   READINESS GATES
kubernetes-bootcamp-658f6cbd58-4wn86   1/1     Running   0          108m    10.244.0.12   minikube   <none>           <none>
kubernetes-bootcamp-658f6cbd58-lg8n2   1/1     Running   0          9m51s   10.244.0.13   minikube   <none>           <none>
```

Rolling update:

```PowerShell
PS C:\Users\renzd> kubectl describe pods
Name:             kubernetes-bootcamp-658f6cbd58-4wn86
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 11:20:08 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=658f6cbd58
                  version=v1
Annotations:      <none>
Status:           Running
IP:               10.244.0.12
IPs:
  IP:           10.244.0.12
Controlled By:  ReplicaSet/kubernetes-bootcamp-658f6cbd58
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://332885bcfa1447000818aada1c68a3bd3bdaecb010f5d7d0d7c8ba68824d88f4
    Image:          gcr.io/google-samples/kubernetes-bootcamp:v1
    Image ID:       docker-pullable://gcr.io/google-samples/kubernetes-bootcamp@sha256:0d6b8ee63bb57c5f5b6156f446b3bc3b3c143d233037f3a2f00e279c8fcc64af
# ...
Name:             kubernetes-bootcamp-658f6cbd58-lg8n2
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 12:58:37 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=658f6cbd58
Annotations:      <none>
Status:           Running
IP:               10.244.0.13
IPs:
  IP:           10.244.0.13
Controlled By:  ReplicaSet/kubernetes-bootcamp-658f6cbd58
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://b18104d477dc55f38775cf88edbdd90b38cbe86cd4d6afbdd6fedf7cb847393b
    Image:          gcr.io/google-samples/kubernetes-bootcamp:v1
    Image ID:       docker-pullable://gcr.io/google-samples/kubernetes-bootcamp@sha256:0d6b8ee63bb57c5f5b6156f446b3bc3b3c143d233037f3a2f00e279c8fcc64af
# ...
PS C:\Users\renzd> kubectl set image deployments/kubernetes-bootcamp kubernetes-bootcamp=docker.io/jocatalin/kubernetes-bootcamp:v2
deployment.apps/kubernetes-bootcamp image updated

# Verifieer update
PS C:\Users\renzd> kubectl rollout status deployments/kubernetes-bootcamp
deployment "kubernetes-bootcamp" successfully rolled outkubectl describe pods
PS C:\Users\renzd> kubectl rollout status deployments/kubernetes-bootcamp
deployment "kubernetes-bootcamp" successfully rolled out
PS C:\Users\renzd> kubectl describe pods
Name:             kubernetes-bootcamp-57cc954bb9-bwn68
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 13:13:21 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=57cc954bb9
Annotations:      <none>
Status:           Running
IP:               10.244.0.16
IPs:
  IP:           10.244.0.16
Controlled By:  ReplicaSet/kubernetes-bootcamp-57cc954bb9
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://bd6dce2eab5bd2ca8cc1c6a2710bda6da1bb9254e4f6a199714df787c725ef9c
    Image:          docker.io/jocatalin/kubernetes-bootcamp:v2
    Image ID:       docker-pullable://jocatalin/kubernetes-bootcamp@sha256:fb1a3ced00cecfc1f83f18ab5cd14199e30adc1b49aa4244f5d65ad3f5feb2a5
# ...
Name:             kubernetes-bootcamp-57cc954bb9-krnd8
Namespace:        default
Priority:         0
Service Account:  default
Node:             minikube/192.168.59.100
Start Time:       Wed, 26 Nov 2025 13:13:27 +0100
Labels:           app=kubernetes-bootcamp
                  pod-template-hash=57cc954bb9
Annotations:      <none>
Status:           Running
IP:               10.244.0.17
IPs:
  IP:           10.244.0.17
Controlled By:  ReplicaSet/kubernetes-bootcamp-57cc954bb9
Containers:
  kubernetes-bootcamp:
    Container ID:   docker://f4deeee8d8fc44a2381f4f40c18a0c395e251fef08da25adb9c3b0d67c680aa0
    Image:          docker.io/jocatalin/kubernetes-bootcamp:v2
    Image ID:       docker-pullable://jocatalin/kubernetes-bootcamp@sha256:fb1a3ced00cecfc1f83f18ab5cd14199e30adc1b49aa4244f5d65ad3f5feb2a5
    # ...

# Rollback na update
PS C:\Users\renzd> kubectl set image deployments/kubernetes-bootcamp kubernetes-bootcamp=gcr.io/google-samples/kubernetes-bootcamp:v10
deployment.apps/kubernetes-bootcamp image updated
PS C:\Users\renzd> kubectl rollout undo deployments/kubernetes-bootcamp
deployment.apps/kubernetes-bootcamp rolled back
# Cluster opruimen na deze opdracht
PS C:\Users\renzd> kubectl delete deployments/kubernetes-bootcamp services/kubernetes-bootcamp
deployment.apps "kubernetes-bootcamp" deleted from default namespace
service "kubernetes-bootcamp" deleted from default namespace
```

### 4.2.2. Working with manifest files

Map 4.2 in terminal: `cd "C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2"`

```PowerShell
# Deployen + service creëeren
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl apply -f bootcamp-deployment.yml
deployment.apps/bootcamp-deployment created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl apply -f bootcamp-service.yml
service/bootcamp-service created
# Controle
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> minikube service bootcamp-service
┌───────────┬──────────────────┬─────────────┬─────────────────────────────┐
│ NAMESPACE │       NAME       │ TARGET PORT │             URL             │
├───────────┼──────────────────┼─────────────┼─────────────────────────────┤
│ default   │ bootcamp-service │ 8080        │ http://192.168.59.100:31237 │
└───────────┴──────────────────┴─────────────┴─────────────────────────────┘
🎉  Opening service default/bootcamp-service in default browser...
```

![4.2.2 controle service bereikbaar](img/report4-img/browser-check-service-4.2.2.png)

Update versie door in bootcamp-all.yml: `image: docker.io/jocatalin/kubernetes-bootcamp:v2` en voer daarna `kubectl apply -f bootcamp-all.yml` uit.
Check browser: `Hello Kubernetes bootcamp! | Running on: bootcamp-all-deployment-59565fdb54-2g9t9 | v=2`

## 4.3. Labels and selectors

```powershell
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl label pods bootcamp-all-deployment-59565fdb54-2g9t9 application_type=demo
pod/bootcamp-all-deployment-59565fdb54-2g9t9 labeled
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl label pods bootcamp-all-deployment-59565fdb54-xr6hv application_type=demo
pod/bootcamp-all-deployment-59565fdb54-xr6hv labeled
# label wijzigen
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl label pods bootcamp-all-deployment-59565fdb54-xr6hv application_type=test --overwrite
pod/bootcamp-all-deployment-59565fdb54-xr6hv labeled
# Labels bij pods
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl get pods --show-labels
NAME                                       READY   STATUS    RESTARTS   AGE   LABELS
bootcamp-all-deployment-59565fdb54-2g9t9   1/1     Running   0          28m   app=bootcamp,application_type=demo,pod-template-hash=59565fdb54
bootcamp-all-deployment-59565fdb54-xr6hv   1/1     Running   0          28m   app=bootcamp,application_type=test,pod-template-hash=59565fdb54
bootcamp-deployment-78f8fbbf-k82ml         1/1     Running   0          88m   app=bootcamp,pod-template-hash=78f8fbbf
# Pod verwijderen met label demo
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl delete pods -l application_type=demo
pod "bootcamp-all-deployment-59565fdb54-2g9t9" deleted from default namespace
# Check -> automatisch opnieuw aangemaakt, nu zonder label application_type
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl get pods --show-labels
NAME                                       READY   STATUS    RESTARTS   AGE   LABELS
bootcamp-all-deployment-59565fdb54-nh89n   1/1     Running   0          46s   app=bootcamp,pod-template-hash=59565fdb54
bootcamp-all-deployment-59565fdb54-xr6hv   1/1     Running   0          31m   app=bootcamp,application_type=test,pod-template-hash=59565fdb54
bootcamp-deployment-78f8fbbf-k82ml         1/1     Running   0          91m   app=bootcamp,pod-template-hash=78f8fbbf
# Label wissen van pod
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl label pod bootcamp-all-deployment-59565fdb54-xr6hv application_type-
pod/bootcamp-all-deployment-59565fdb54-xr6hv unlabeled
# Alle Kubernetes resources verwijderen
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.2> kubectl delete all --all
pod "bootcamp-all-deployment-59565fdb54-nh89n" deleted from default namespace
pod "bootcamp-all-deployment-59565fdb54-xr6hv" deleted from default namespace
pod "bootcamp-deployment-78f8fbbf-k82ml" deleted from default namespace
service "bootcamp-all-service" deleted from default namespace
service "bootcamp-service" deleted from default namespace
service "kubernetes" deleted from default namespace
deployment.apps "bootcamp-all-deployment" deleted from default namespace
deployment.apps "bootcamp-deployment" deleted from default namespace
```

### 4.3.2 Labels in manifest file

```powershell
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl apply -f example-pods-with-labels.yml
pod/fe-dev created
pod/fe-acceptance created
pod/fe-prod created
pod/api-dev created
pod/api-acceptance created
pod/api-prod created
pod/db-dev created
pod/db-acceptance created
pod/db-prod created
# pods = prod
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods -l env=production
NAME       READY   STATUS    RESTARTS   AGE
api-prod   1/1     Running   0          80s
db-prod    1/1     Running   0          80s
fe-prod    1/1     Running   0          81s
# Pods ongelijk aan prod
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods -l env!=production
NAME             READY   STATUS    RESTARTS   AGE
api-acceptance   1/1     Running   0          4m59s
api-dev          1/1     Running   0          4m59s
db-acceptance    1/1     Running   0          4m58s
db-dev           1/1     Running   0          4m58s
fe-acceptance    1/1     Running   0          4m59s
fe-dev           1/1     Running   0          4m59s
# Pods uit meerdere labels
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods -l 'env in (development,acceptance)'
NAME             READY   STATUS    RESTARTS   AGE
api-acceptance   1/1     Running   0          6m3s
api-dev          1/1     Running   0          6m3s
db-acceptance    1/1     Running   0          6m2s
db-dev           1/1     Running   0          6m2s
fe-acceptance    1/1     Running   0          6m3s
fe-dev           1/1     Running   0          6m3s
# release 2.0
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods -l release_version=2.0
NAME             READY   STATUS    RESTARTS   AGE
api-acceptance   1/1     Running   0          13m
api-dev          1/1     Running   0          13m
db-acceptance    1/1     Running   0          13m
db-dev           1/1     Running   0          13m
fe-acceptance    1/1     Running   0          13m
fe-dev           1/1     Running   0          13m
# team api, release 2.0
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods -l 'team=api,release_version=2.0'
NAME             READY   STATUS    RESTARTS   AGE
api-acceptance   1/1     Running   0          16m
api-dev          1/1     Running   0          16m
# verwijderen pods uit dev
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl delete pods -l env=development
pod "api-dev" deleted from default namespace
pod "db-dev" deleted from default namespace
pod "fe-dev" deleted from default namespace
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl get pods
NAME             READY   STATUS    RESTARTS   AGE
api-acceptance   1/1     Running   0          17m
api-prod         1/1     Running   0          17m
db-acceptance    1/1     Running   0          17m
db-prod          1/1     Running   0          17m
fe-acceptance    1/1     Running   0          17m
fe-prod          1/1     Running   0          17m
# Relaunch verwijderde pods
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.3> kubectl apply -f example-pods-with-labels.yml
pod/fe-dev created
pod/fe-acceptance unchanged
pod/fe-prod unchanged
pod/api-dev created
pod/api-acceptance unchanged
pod/api-prod unchanged
pod/db-dev created
pod/db-acceptance unchanged
pod/db-prod unchanged
```

## 4.4. Deploy a multi-tier web application

```ps
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/redis-leader-deployment.yaml
deployment.apps/redis-leader created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods
NAME                            READY   STATUS    RESTARTS   AGE
redis-leader-665d87459f-49d2b   1/1     Running   0          4m4s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl logs -f deployment/redis-leader
1:C 26 Nov 2025 16:25:58.326 # oO0OoO0OoO0Oo Redis is starting oO0OoO0OoO0Oo
1:C 26 Nov 2025 16:25:58.327 # Redis version=6.0.5, bits=64, commit=00000000, modified=0, pid=1, just started
1:C 26 Nov 2025 16:25:58.327 # Warning: no config file specified, using the default config. In order to specify a config file use redis-server /path/to/redis.conf
1:M 26 Nov 2025 16:25:58.331 * Running mode=standalone, port=6379.
1:M 26 Nov 2025 16:25:58.331 # Server initialized
1:M 26 Nov 2025 16:25:58.332 # WARNING you have Transparent Huge Pages (THP) support enabled in your kernel. This will create latency and memory usage issues with Redis. To fix this issue run the command 'echo never > /sys/kernel/mm/transparent_hugepage/enabled' as root, and add it to your /etc/rc.local in order to retain the setting after a reboot. Redis must be restarted after THP is disabled.
1:M 26 Nov 2025 16:25:58.333 * Ready to accept connections
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/redis-leader-service.yaml

service/redis-leader created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get service
NAME           TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
kubernetes     ClusterIP   10.96.0.1        <none>        443/TCP    55m
redis-leader   ClusterIP   10.104.231.128   <none>        6379/TCP   9s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/redis-follower-deployment.yaml
deployment.apps/redis-follower created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods
NAME                              READY   STATUS              RESTARTS   AGE
redis-follower-66847965fb-5g7fm   0/1     Pending             0          5s
redis-follower-66847965fb-nwvkq   0/1     ContainerCreating   0          5s
redis-leader-665d87459f-49d2b     1/1     Running             0          8m49s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/redis-follower-service.yaml
service/redis-follower created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get service
NAME             TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
kubernetes       ClusterIP   10.96.0.1        <none>        443/TCP    58m
redis-follower   ClusterIP   10.100.209.71    <none>        6379/TCP   5s
redis-leader     ClusterIP   10.104.231.128   <none>        6379/TCP   2m49s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/frontend-deployment.yaml
deployment.apps/frontend created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods -l app=guestbook -l tier=frontend
NAME                        READY   STATUS              RESTARTS   AGE
frontend-6b46678c94-jj4jg   0/1     ContainerCreating   0          5s
frontend-6b46678c94-qcnnb   0/1     ContainerCreating   0          5s
frontend-6b46678c94-tmpjm   0/1     ContainerCreating   0          5s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f https://k8s.io/examples/application/guestbook/frontend-service.yaml
service/frontend created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get services
NAME             TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
frontend         ClusterIP   10.105.0.221     <none>        80/TCP     5s
kubernetes       ClusterIP   10.96.0.1        <none>        443/TCP    63m
redis-follower   ClusterIP   10.100.209.71    <none>        6379/TCP   4m57s
redis-leader     ClusterIP   10.104.231.128   <none>        6379/TCP   7m41s
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl port-forward svc/frontend 8080:80
Forwarding from 127.0.0.1:8080 -> 80
Forwarding from [::1]:8080 -> 80
Handling connection for 8080
```

![Guestbook bij 4.4 web app](img/report4-img/guestbook-4.4-web-app.png)

```powershell
PS C:\Users\renzd> kubectl get service frontend
NAME       TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
frontend   ClusterIP   10.105.0.221   <none>        80/TCP    4m13s
```

Zet 'type: LoadBalancer' uit commentaar in frontend-service.yaml.

```powershell
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -f frontend-service.yaml
service/frontend configured
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get service frontend
NAME       TYPE           CLUSTER-IP     EXTERNAL-IP   PORT(S)        AGE
frontend   LoadBalancer   10.105.0.221   <pending>     80:30355/TCP   8m26s
# Blijft op pending staan omdat voor external ip een cloud provider nodig is
# Dus gaan we deze stap overslaan
# Scalen
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl scale deployment frontend --replicas=5
deployment.apps/frontend scaled
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods
NAME                              READY   STATUS    RESTARTS   AGE
frontend-6b46678c94-9xfs4         1/1     Running   0          11s
frontend-6b46678c94-gtdf8         1/1     Running   0          11s
frontend-6b46678c94-jj4jg         1/1     Running   0          64m
frontend-6b46678c94-qcnnb         1/1     Running   0          64m
frontend-6b46678c94-tmpjm         1/1     Running   0          64m
redis-follower-66847965fb-5g7fm   1/1     Running   0          66m
redis-follower-66847965fb-nwvkq   1/1     Running   0          66m
redis-leader-665d87459f-49d2b     1/1     Running   0          75m
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl scale deployment frontend --replicas=2
deployment.apps/frontend scaled
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods
NAME                              READY   STATUS    RESTARTS   AGE
frontend-6b46678c94-qcnnb         1/1     Running   0          64m
frontend-6b46678c94-tmpjm         1/1     Running   0          64m
redis-follower-66847965fb-5g7fm   1/1     Running   0          67m
redis-follower-66847965fb-nwvkq   1/1     Running   0          67m
redis-leader-665d87459f-49d2b     1/1     Running   0          76m
# Verwijderen
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl delete deployment -l app=redis
deployment.apps "redis-follower" deleted from default namespace
deployment.apps "redis-leader" deleted from default namespace
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl delete service -l app=redis
service "redis-follower" deleted from default namespace
service "redis-leader" deleted from default namespace
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl delete deployment frontend
deployment.apps "frontend" deleted from default namespace
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl delete service frontend
service "frontend" deleted from default namespace
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get pods
No resources found in default namespace.
```

### Optioneel

Download de bestanden:

- mysql-deployment.yaml
- wordpress-deployment.yaml

Maak het bestand kustomization.yaml:

```yml
secretGenerator:
  - name: mysql-pass
    literals:
      - password=ohmysql
```

Begin met deployen:

```powershell
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl apply -k ./
secret/mysql-pass-c7b5t47b42 created
PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get secrets
NAME                    TYPE     DATA   AGE
mysql-pass-c7b5t47b42   Opaque   1      7s
```

Ik stop hier want `kubectl get pvc` blijft maar op no resources staan...

## Demo

### 1. Kubernetes cluster

Kubernetes cluster tonen in dashboard: `minikube dashboard`.

Via CLI -> kubectl: _zie cheat-sheet_

<!-- ```shell
kubectl cluster-info
kubectl get nodes
kubectl get all --all-namespaces
kubectl get pods --show-labels
kubectl get deployments
kubectl get svc
kubectl top pods
``` -->

### 2. Applicaties op cluster

Toon clusters **webbrowser**:

- _Vb:_ Nodeport app: `minikube ip` en `http://<minikube-ip>:<nodeport>` (kubectl get services)
- hello-node
- kubernetes bootcamp
- ... _zie dashboard_
<!-- - Loadbalancer app: `kubectl get service loadbalancer` -->

**CLI:**

_zie cheat-sheet_

<!-- ```shell
kubectl get deployment <naam> -o wide
kubectl get rs -l app=<naam>
kubectl get pods -l app=<naam> --show-labels
kubectl get svc -l app=<naam>
kubectl describe deployment <naam>
kubectl describe pod <podnaam>
kubectl describe svc <naam>
``` -->

### 3. Filter op label en operatie uitvoeren op label

- Filter op 1 en meerdere label(s) _zie cheat-sheet -> labels_

### 4. Schalen bootcamp-all

1. 5 replica's -> **manifest file:** 4.2 -> bootcamp-all.yml
2. Wijzigingen toepassen: `kubectl apply -f bootcamp-all.yml`
3. Wijzigingen tonen: `kubectl get deployment bootcamp-all` `kubectl get pods -l app=bootcamp-all`

### 5. Cheat sheet + report tonen

## Resources

List all sources of useful information that you encountered while completing this assignment: books, manuals, HOWTO's, blog posts, etc.

### ChatGPT

PS C:\Users\renzd\OneDrive - Hogeschool Gent\TI-4\Semester 1\Infrastructure automation\infra-2526-renzdb\kubernetes\4.4> kubectl get service frontend
NAME TYPE CLUSTER-IP EXTERNAL-IP PORT(S) AGE
frontend LoadBalancer 10.105.0.221 <pending> 80:30355/TCP 55m

Waarom blijft external ip op pending staan?
ChatGPT zei:

In Minikube (of elke lokale Kubernetes–omgeving zonder cloud load balancer) blijft een LoadBalancer service altijd op:

EXTERNAL-IP <pending>

Dat is normaal gedrag — en de reden is eenvoudig:

🚫 Waarom blijft EXTERNAL-IP op <pending>?

Een LoadBalancer service vereist een cloud provider load balancer, zoals:

AWS ELB / NLB

Azure Load Balancer

GCP Load Balancer

DigitalOcean LB

Maar Minikube heeft geen cloud provider, dus Kubernetes kan geen externe load balancer aanmaken.

Daarom blijft het veld:

EXTERNAL-IP = <pending>

✅ Hoe dit in Minikube wél werkt

Minikube heeft een ingebouwde workaround:

👉 minikube service <service-name>

Deze opent automatisch een tunnel naar je service.

Voor jou:

minikube service frontend

Dit opent een browser of toont een URL zoals:

http://127.0.0.1:56324

Dit simuleert een echte LoadBalancer.

🛠️ Alternatief: Minikube tunnel

Je kunt ook zelf een tunnel opzetten (vereist admin rechten):

minikube tunnel

Dan wordt EXTERNAL-IP niet meer pending, maar bv.:

192.168.49.2

Let op: dit blijft draaien tot je het venster sluit.

🟢 Wanneer krijg je wél een echte EXTERNAL-IP?

Alleen als je Kubernetes draait op:

AWS EKS

GCP GKE

Azure AKS

DigitalOcean Kubernetes

Bare-metal LB via MetalLB

✔️ Samengevat
Platform EXTERNAL-IP behaviour
Minikube ❌ <pending> → normaal
Docker Desktop Kubernetes ❌ <pending>
Cloud provider cluster ✅ krijgt echte externe IP
Minikube + tunnel ✔️ wél een extern IP via minikube tunnel
Wil je dat ik LoadBalancer → NodePort → Ingress helder voor je uitleg met schema’s?

---

PS C:\Users\renzd> curl http://"$(minikube ip):$NODE_PORT"
curl : Kan geen verbinding met de externe server maken
At line:1 char:1

- curl http://"$(minikube ip):$NODE_PORT"
- ```
    + CategoryInfo          : InvalidOperation: (System.Net.HttpWebRequest:HttpWebRequest) [Invoke-WebRequest], WebException
    + FullyQualifiedErrorId : WebCmdletWebResponseException,Microsoft.PowerShell.Commands.InvokeWebRequestCommand
  ```

Moet dat commando terug bij gewerkt worden naar powershell variant? Of is dat omdat mijn service is verwijdert?
ChatGPT zei:
Dit kan twee oorzaken hebben:
✅ 1. Het commando moet aangepast worden voor PowerShell

In bash:

curl http://"$(minikube ip):$NODE_PORT"

In PowerShell werkt "$(...)" niet op dezelfde manier.

Je moet dit doen:

$MINIKUBE_IP = minikube ip
curl "http://$MINIKUBE_IP`:$NODE_PORT"

Let op:

Backtick vóór de dubbele punt: `: → PowerShell ziet anders $MINIKUBE_IP:$NODE_PORT fout.

Geen $(...) syntax gebruiken voor concatenatie.

❌ Jouw foutmelding:
Kan geen verbinding met de externe server maken

➡️ Dit betekent dat de service niet bereikbaar is op die NodePort.

✅ 2. Controleer of de service nog bestaat (waarschijnlijk niet)

Voer uit:

kubectl get svc

Je zou moeten zien:

kubernetes-bootcamp NodePort 8080:32370/TCP ...

Indien weg → dan kan minikube niets doorsturen, dus curl faalt.

🧪 Check of je service wel luistert op die NodePort
kubectl describe svc kubernetes-bootcamp

Je moet een regel zien zoals:

NodePort: <unset> 32370/TCP

Je $NODE_PORT moet overeenkomen met dat nummer.

🧩 Mogelijke scenario's
❗ Scenario A — Je service bestaat niet meer

Dan krijg je altijd connection refused.

Oplossing:

kubectl expose deployment kubernetes-bootcamp --type=NodePort --port=8080

❗ Scenario B — De Pod bestaat wel, maar de deployment niet

Check:

kubectl get pods
kubectl get deployments

❗ Scenario C — Minikube is niet actief

Test:

minikube status

🔧 Werkende volledige PowerShell flow

# 1. Pod en service checken

kubectl get pods
kubectl get svc

# 2. NodePort ophalen

$NODE_PORT = kubectl get svc kubernetes-bootcamp --template "{{(index .spec.ports 0).nodePort}}"
$NODE_PORT = $NODE_PORT.Trim()

# 3. IP ophalen

$MINIKUBE_IP = minikube ip

# 4. Curl doen

curl "http://$MINIKUBE_IP`:$NODE_PORT"

✔️ Wil je dat ik al je Minikube + kubectl bash commando’s automatisch omzet naar PowerShell in één handig overzicht?
