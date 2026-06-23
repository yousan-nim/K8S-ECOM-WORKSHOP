# Kubernetes Workshop — helper commands
# ใช้: make help

ECOM_DIR ?= ../ECOM-GOLANG
NS       ?= ecom
TAG      ?= local

.DEFAULT_GOAL := help

## ── Cluster ──────────────────────────────────────────────
up: ## เปิด minikube cluster (4 cpu / 6g)
	minikube start --cpus=4 --memory=6g
	minikube addons enable ingress
	minikube addons enable metrics-server

down: ## ปิด cluster (ข้อมูลยังอยู่)
	minikube stop

nuke: ## ลบ cluster ทิ้งทั้งหมด
	minikube delete

## ── Images ───────────────────────────────────────────────
images: image-catalog image-order image-payment ## build ทั้ง 3 services เข้า minikube

image-catalog: ## build catalog image เข้า minikube
	minikube image build -t ecom/catalog-service:$(TAG) --build-arg SERVICE=catalog $(ECOM_DIR)

image-order: ## build order image เข้า minikube
	minikube image build -t ecom/order-service:$(TAG) --build-arg SERVICE=order $(ECOM_DIR)

image-payment: ## build payment image เข้า minikube
	minikube image build -t ecom/payment-service:$(TAG) --build-arg SERVICE=payment $(ECOM_DIR)

## ── Workshop ─────────────────────────────────────────────
deploy: ## deploy ทั้งระบบ (lab 05)
	kubectl apply -f labs/05-full-stack/

status: ## ดูสถานะทุกอย่างใน namespace ecom
	kubectl get all -n $(NS)

watch: ## ดู pods แบบ live
	kubectl get pods -n $(NS) -w

logs-%: ## ดู log ของ service เช่น: make logs-catalog
	kubectl logs -n $(NS) -l app=$* -f --tail=100

clean: ## ลบทุกอย่างใน namespace ecom
	kubectl delete namespace $(NS) --ignore-not-found

help: ## แสดงคำสั่งทั้งหมด
	@grep -E '^[a-zA-Z_%-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

.PHONY: up down nuke images image-catalog image-order image-payment deploy status watch clean help
