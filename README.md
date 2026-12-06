# C-RAN IaC
 
Provisionnement automatisé d'une infrastructure **C-RAN** avec **Terraform** et **Docker**, avec supervision **Prometheus + Grafana**.
 
> RU, DU et CU sont des simulations en Python. Terraform provisionne l'infrastructure qui les héberge.
 
## Architecture
 
```
 cran-ru-1..n  --(fronthaul 172.20.0.0/24)-->  cran-du  --(midhaul 172.21.0.0/24)-->  cran-cu
 
 cAdvisor --> Prometheus (:9090) --> Grafana (:3000)     réseau monitoring 172.22.0.0/24
```
 
| Composant | Rôle |
|---|---|
| RU | Envoie des messages `IQ-sample-N` toutes les 3 s |
| DU | Reçoit de la RU et relaie à la CU (connectée aux 2 réseaux) |
| CU | Reçoit et journalise |
 
## Structure
 
```
cran-iac/
├── main.tf          # réseaux, image, conteneurs RU / DU / CU
├── variables.tf
├── outputs.tf
├── monitoring.tf    # cAdvisor, Prometheus, Grafana
├── apps/            # ru.py, du.py, cu.py
└── monitoring/      # prometheus.yml, grafana/datasources.yml
```
 
## Prérequis
 
Windows 11 + WSL2 (Ubuntu), Docker Desktop, Terraform. Travailler dans `~/cran-iac` (pas dans `/mnt/c`).
 
## Déploiement
 
```bash
git clone https://github.com/niemaelmalki/cran-iac.git
cd cran-iac
terraform init
terraform apply
```
 
Changer le nombre de RU (entre 1 et 5) :
 
```bash
terraform apply -var="ru_count=3"
```
 
## Vérification
 
```bash
docker ps
docker logs cran-cu
```
 
Résultat attendu : `[CU] Reçu : RU1:IQ-sample-1 | traité par DU`
 
## Supervision
 
| Service | URL |
|---|---|
| Grafana | http://localhost:3000 (admin / admin) |
| Prometheus | http://localhost:9090 |
 
## Nettoyage
 
```bash
terraform destroy
```
