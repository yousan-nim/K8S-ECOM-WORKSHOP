# Lab 00 — Setup 🛠️

ก่อนเริ่ม เราต้องมี (1) cluster สำหรับเล่น และ (2) image ของแอปอยู่ใน cluster นั้น

## 1. ติดตั้งเครื่องมือ

```bash
brew install minikube kubectl
# เช็คว่าได้แล้ว
minikube version
kubectl version --client
```

- **minikube** = Kubernetes cluster จำลอง 1 node บนเครื่องเรา (ไม่ต้องใช้ cloud)
- **kubectl** = CLI สำหรับสั่งงาน cluster

## 2. เปิด cluster

```bash
minikube start --cpus=4 --memory=6g

# เปิด addon ที่จะใช้ใน lab หลังๆ
minikube addons enable ingress          # สำหรับ lab 06
minikube addons enable metrics-server   # สำหรับ lab 08 (HPA)
```

ตรวจว่า cluster พร้อม:
```bash
kubectl get nodes
# NAME       STATUS   ROLES           AGE   VERSION
# minikube   Ready    control-plane   1m    v1.3x.x
```

> 💡 ทั้งหมดนี้ย่อเหลือ `make up` ได้

## 3. Build image ของแอปเข้า cluster ⭐ (จุดที่คนพลาดบ่อย)

minikube มี Docker daemon **แยกของตัวเอง** — image ที่ build บนเครื่อง host มันมองไม่เห็น
เราต้อง build image เข้าไปใน minikube โดยตรง:

```bash
# จากโฟลเดอร์ K8S/
make images

# เทียบเท่าการรัน 3 คำสั่งนี้ (build context = โปรเจกต์ ECOM-GOLANG):
minikube image build -t ecom/catalog-service:local --build-arg SERVICE=catalog ../ECOM-GOLANG
minikube image build -t ecom/order-service:local   --build-arg SERVICE=order   ../ECOM-GOLANG
minikube image build -t ecom/payment-service:local --build-arg SERVICE=payment ../ECOM-GOLANG
```

ตรวจว่า image อยู่ใน cluster แล้ว:
```bash
minikube image ls | grep ecom
# ecom/catalog-service:local
# ecom/order-service:local
# ecom/payment-service:local
```

> ⚠️ เพราะ image เป็น local ทุก manifest ใน workshop จึงตั้ง
> `imagePullPolicy: IfNotPresent` เพื่อไม่ให้ K8s พยายามไปดึงจาก internet

## ✅ เช็คก่อนไปต่อ
- [ ] `kubectl get nodes` ขึ้น `Ready`
- [ ] `minikube image ls | grep ecom` เห็นครบ 3 ตัว

ไปต่อ → [Lab 01 — Pod](../01-pod/)
