# Wanderlust on AWS EKS (Terraform + Jenkins)

A MERN travel blog deployed to Amazon EKS by a Jenkins pipeline.

Application code is from [LondheShubham153/Wanderlust-Mega-Project](https://github.com/LondheShubham153/Wanderlust-Mega-Project) (MIT, see LICENSE).

```
Terraform -> VPC, EKS, Jenkins EC2
GitHub -> Jenkins CI (Trivy -> Docker build -> Docker Hub) -> Jenkins CD (kubectl) -> EKS
Browser -> Nginx -> /api -> Node.js -> MongoDB + Redis
```

## 1. Tools on your laptop (Windows PowerShell)
```powershell
winget install Hashicorp.Terraform Amazon.AWSCLI Kubernetes.kubectl Helm.Helm
aws configure
```

## 2. Create the infrastructure (this starts AWS charges)
Push all files to GitHub first: the Jenkins server clones this repository when it is created.
If your public IP changes, update `terraform.tfvars` and run `terraform apply` again.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # put your public IP in it
terraform init
terraform plan
terraform apply
```

## 3. Namespace and secret
Run the `kubeconfig_command` printed by Terraform, then in Git Bash:
```bash
kubectl create namespace wanderlust
kubectl create secret generic wanderlust-secrets -n wanderlust --from-literal=jwt-secret=$(openssl rand -hex 32)
```

## 4. Jenkins
Wait about 10 minutes, then open `jenkins_url`. For the first password, open the instance in the
EC2 console, choose Connect > Session Manager, and run:
```bash
sudo docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```
- Install the suggested plugins and check that Email Extension is installed
- Add the credential `dockerhub-cred` (Docker Hub username and access token)
- Optional: configure Extended E-mail Notification
- New Pipeline job `Wanderlust-CD`: this repository, branch `main`, script path `cd/Jenkinsfile`. In its settings tick "This project is parameterized" and add a String parameter `IMAGE_TAG`
- New Pipeline job `Wanderlust-CI`: this repository, branch `main`, script path `Jenkinsfile`
- Run `Wanderlust-CI` once with Build Now. It starts the CD job when it succeeds

## 5. Open the app
```bash
kubectl get nodes -o wide      # copy an EXTERNAL-IP
kubectl get pods -n wanderlust
```
Load the sample posts **before** opening the site (otherwise Redis caches an empty list):
```bash
kubectl exec -i -n wanderlust deploy/mongo-deployment -- mongoimport --db wanderlust --collection posts --jsonArray < backend/data/sample_posts.json
```
Open `http://<EXTERNAL-IP>:31000`.

## 6. Monitoring
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace --set alertmanager.enabled=false
kubectl get secret -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 -d
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```
Open `http://localhost:3000` (user `admin`).

## 7. Delete everything
```bash
cd terraform
terraform destroy
```
Then check the EC2, EKS and EBS pages in the console.

## Limits of this demo
- MongoDB uses `emptyDir`, so data is lost when its pod is replaced
- The posts API has no authentication, and the sign-in pages are only a UI
- Plain HTTP, open to your IP only
- Terraform state is kept locally
