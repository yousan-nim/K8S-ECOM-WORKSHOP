# 🚀 Kubernetes Workshop — Deploy แอป E-commerce จริงขึ้น K8s

Workshop นี้สอน Kubernetes แบบ **hands-on** โดยใช้แอปจริงจากโปรเจกต์
[`ECOM-GOLANG`](../ECOM-GOLANG) — ระบบ e-commerce แบบ microservices ที่เขียนด้วย Go

> เป้าหมาย: จบ workshop นี้คุณจะ deploy ระบบ microservices ครบชุด (3 services + 3 databases +
> Kafka + gateway) ขึ้น Kubernetes cluster ได้เอง พร้อมเข้าใจ Pod, Deployment, Service,
> ConfigMap, Secret, Probe, Ingress, autoscaling และ rolling update

---

## 📦 แอปที่เราจะ deploy

```
                         ┌─────────────┐
   ผู้ใช้  ──HTTP──▶      │   gateway   │  (nginx, Ingress)
                         │  /catalog   │
                         │  /order     │
                         │  /payment   │
                         └──────┬──────┘
              ┌─────────────────┼─────────────────┐
              ▼                 ▼                 ▼
       ┌────────────┐    ┌────────────┐    ┌────────────┐
       │  catalog   │    │   order    │    │  payment   │   ← Go services
       │   :8081    │◀──▶│   :8082    │◀──▶│   :8083    │
       └─────┬──────┘    └─────┬──────┘    └─────┬──────┘
             ▼                 ▼                 ▼
       ┌──────────┐      ┌──────────┐      ┌──────────┐
       │ postgres │      │ postgres │      │ postgres │     ← Database per service
       │ catalog  │      │  order   │      │ payment  │
       └──────────┘      └──────────┘      └──────────┘
             └─────────────────┼─────────────────┘
                               ▼
                        ┌─────────────┐
                        │  redpanda   │  ← Kafka broker (choreography saga)
                        │   :9092     │
                        └─────────────┘
```

| Service | Port | Health (liveness) | Ready (readiness) |
|---------|------|-------------------|-------------------|
| catalog | 8081 | `/healthz` | `/readyz` |
| order   | 8082 | `/healthz` | `/readyz` |
| payment | 8083 | `/healthz` | `/readyz` |

---

## 🗺️ แผนการเรียน (Labs)

แต่ละ lab อยู่ในโฟลเดอร์ `labs/` มี `README.md` ของตัวเอง ทำเรียงตามลำดับ:

| Lab | หัวข้อ | เรียนรู้อะไร |
|-----|--------|-------------|
| [00](labs/00-setup/) | **Setup** | ติดตั้ง minikube + kubectl, build images เข้า cluster |
| [01](labs/01-pod/) | **Pod** | หน่วยเล็กที่สุด รัน catalog 1 ตัว, ดู log, exec เข้าไป |
| [02](labs/02-deployment-service/) | **Deployment + Service** | รันหลาย replica + เปิด network ถาวร |
| [03](labs/03-config-secret/) | **ConfigMap + Secret** | แยก config / ข้อมูลลับออกจาก image |
| [04](labs/04-database/) | **Database + Storage** | Postgres + PersistentVolume (PVC) |
| [05](labs/05-full-stack/) | **Full Stack** ⭐ | deploy ทั้งระบบครบชุดด้วย apply เดียว |
| [06](labs/06-ingress/) | **Ingress** | gateway เปิดสู่ภายนอกแบบ path-based routing |
| [07](labs/07-probes-rollout/) | **Probes & Rollout** | health check, rolling update, rollback |
| [08](labs/08-autoscaling/) | **Autoscaling (HPA)** | เพิ่ม/ลด pod อัตโนมัติตาม load |
| [99](labs/99-cleanup/) | **Cleanup** | ลบทุกอย่างเก็บกวาด |

---

## ⚡ Quick Start

```bash
# 1. ติดตั้งเครื่องมือ (Mac)
brew install minikube kubectl

# 2. เปิด cluster
minikube start --cpus=4 --memory=6g

# 3. build images ของแอปเข้า cluster (ใช้ Makefile ช่วย)
make images

# 4. ทำ lab ตามลำดับ — เริ่มที่ labs/00-setup/README.md
```

มี `Makefile` ช่วยรวบคำสั่งบ่อยๆ ไว้ — พิมพ์ `make help` เพื่อดูทั้งหมด

---

## 🧠 3 แนวคิดที่ต้องจำให้ขึ้นใจ

1. **Declarative** — คุณ *ประกาศ* สถานะที่ต้องการใน YAML แล้ว `kubectl apply` ส่วน K8s ทำให้เป็นจริงและ
   *รักษา* สถานะนั้นไว้เอง (pod ตาย → เปิดใหม่ให้)
2. **Labels & Selectors** — ทุกอย่างเชื่อมกันด้วย label ไม่ใช่ IP. Service หา Pod เจอเพราะ label ตรงกัน
3. **ทุกอย่างเป็น Object** — Pod, Service, ConfigMap... ล้วนเป็น object ที่อธิบายด้วย YAML
   หน้าตาเหมือนกันหมด: `apiVersion / kind / metadata / spec`

> 💡 คำสั่ง debug ที่ใช้บ่อยที่สุดตลอด workshop:
> `kubectl get pods` · `kubectl describe pod <ชื่อ>` · `kubectl logs <ชื่อ>`
