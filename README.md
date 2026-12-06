\# nivard-terraform



Infrastructure AWS as Code (IaC) avec Terraform pour le projet nivard-cloud-v2.



\## Ressources créées



\- \*\*VPC\*\* : réseau privé 10.0.0.0/16

\- \*\*Subnet public\*\* : 10.0.0.0/26

\- \*\*Internet Gateway\*\* + Route Table

\- \*\*Security Group\*\* : SSH restreint, port 3000 ouvert

\- \*\*EC2\*\* : t3.micro Amazon Linux 2023 avec Docker

\- \*\*Elastic IP\*\* : IP publique fixe

\- \*\*ECR\*\* : registre Docker privé

\- \*\*IAM Role\*\* : accès ECR pour l'EC2

\- \*\*CloudWatch Alarm\*\* : alerte CPU > 80%

\- \*\*SNS\*\* : notification email



\## Utilisation



```bash

terraform init

terraform plan

terraform apply

terraform destroy

```



\## Prérequis



\- Terraform installé

\- AWS CLI configuré (`aws configure`)

\- Clé SSH `\~/.ssh/nivard`

