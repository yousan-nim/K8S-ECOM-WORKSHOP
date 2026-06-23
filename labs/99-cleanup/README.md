# Lab 99 — Cleanup 🧹

เก็บกวาดทุกอย่างที่สร้างใน workshop

## ลบทั้งระบบ ecom (เร็วสุด)
ลบ namespace = ลบทุก object ข้างใน (deploy, svc, secret, hpa, ingress, ...)
```bash
kubectl delete namespace ecom
```

> ⚠️ PVC ภายใต้ namespace จะถูกลบไปด้วย → **ข้อมูล DB หายถาวร** (ตั้งใจ ตอนเก็บกวาด)

## ตรวจว่าเหลืออะไรไหม
```bash
kubectl get all -n ecom            # ควรขึ้น "No resources found"
kubectl get pv                     # PV ที่ปล่อยแล้วอาจค้าง — ลบทิ้งได้ถ้าไม่ใช้
```

## ปิด / ลบ cluster
```bash
minikube stop          # ปิดไว้ก่อน (เปิดต่อทีหลังได้ ข้อมูล cluster ยังอยู่)
# หรือ
minikube delete        # ลบ cluster ทิ้งทั้งหมด คืน disk/RAM
```

## ทางลัดจาก Makefile (โฟลเดอร์ K8S/)
```bash
make clean     # = kubectl delete namespace ecom
make down      # = minikube stop
make nuke      # = minikube delete
```

---

## 🎓 จบ Workshop!

คุณได้ลงมือ deploy ระบบ microservices จริงครบชุดบน Kubernetes แล้ว ครอบคลุม:

✅ Pod, Deployment, ReplicaSet · ✅ Service + DNS service discovery
✅ ConfigMap + Secret · ✅ StatefulSet + PVC (storage ถาวร)
✅ Multi-service stack + namespace · ✅ Ingress (path routing)
✅ Probes (liveness/readiness/startup) · ✅ Rolling update + rollback
✅ HPA autoscaling

### ก้าวต่อไป
- **Helm** — แพ็กเกจ manifest เป็น chart ตั้งค่าได้ (เลิก copy-paste YAML)
- **Kustomize** — overlay ต่าง environment (dev/staging/prod) จาก base เดียว
- **GitOps** (ArgoCD / Flux) — deploy อัตโนมัติจาก git
- **NetworkPolicy / RBAC** — ความปลอดภัย
- **CronJob / Job** — งานตามเวลา (เช่น สรุปยอดขายรายวัน)
- **Observability** — Prometheus + Grafana + Loki

ขึ้น cloud จริง: **GKE** (Google), **EKS** (AWS), **AKS** (Azure)
