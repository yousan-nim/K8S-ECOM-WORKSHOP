# Lab 05 — Full Stack ⭐ (deploy ทั้งระบบด้วย apply เดียว)

นี่คือบทรวมร่าง — เอาทุกอย่างจาก lab 01–04 มาประกอบเป็นระบบจริง:
**namespace → secret → 3 postgres → redpanda → catalog/order/payment**

ไฟล์ตั้งชื่อนำหน้าด้วยเลข `00…06` เพราะ `kubectl apply -f <โฟลเดอร์>` จะ apply
**เรียงตามชื่อไฟล์** — ของพื้นฐาน (namespace, secret, DB) จึงถูกสร้างก่อน

## ลงมือทำ

```bash
# ตรวจก่อนว่า build image แล้ว (lab 00)
minikube image ls | grep ecom            # ต้องเห็นครบ 3 ตัว

# deploy ทั้งโฟลเดอร์
kubectl apply -f .
#  → namespace/ecom, secret, 3 statefulset+svc, redpanda, 3 deploy+svc

# ดูทุกอย่างค่อยๆ พร้อม (Ctrl+C ออก)
kubectl get pods -n ecom -w
```

> ⏳ **เป็นเรื่องปกติ** ที่ตอนแรก pod ของ service จะ `CrashLoopBackOff` หรือ `0/1`
> สักครู่ — เพราะ DB/redpanda ยังบูตไม่เสร็จ พอ readiness ผ่าน K8s จะค่อยๆ พามาเป็น
> `Running 1/1` เอง (นี่แหละ self-healing) ถ้าเกิน ~2 นาทียังไม่ขึ้น ดู [แก้ปัญหา](#แก้ปัญหา)

เมื่อทุก pod `READY 1/1`:
```bash
kubectl get all -n ecom        # ดูภาพรวมทั้งระบบ
```

## ทดสอบระบบ

### 1. เรียก service ผ่าน port-forward
```bash
kubectl port-forward -n ecom svc/catalog 8081:8081
# อีก terminal:
curl localhost:8081/healthz        # ok
curl localhost:8081/readyz         # ready (DB เชื่อมได้แล้ว)
```

### 2. ทดสอบ service คุยกันเองภายใน cluster
```bash
kubectl run tester -n ecom --rm -it --image=curlimages/curl --restart=Never -- \
  sh -c 'curl -s http://catalog:8081/readyz && echo && curl -s http://order:8082/readyz'
```

## แผนผัง dependency

```
namespace ecom
   ├── ecom-secret ──────────────┐ (ทุก service ใช้รหัสจากตรงนี้)
   ├── postgres-catalog (STS+PVC) │
   ├── postgres-order   (STS+PVC) │
   ├── postgres-payment (STS+PVC) │
   ├── redpanda (Deploy)          │
   ├── catalog  (Deploy×2) ◀──────┘ ─┐
   ├── order    (Deploy×2) ◀──────────┤ คุยกันผ่าน service DNS
   └── payment  (Deploy×2) ◀──────────┘   (http://catalog:8081 ฯลฯ)
```

## แก้ปัญหา

| อาการ | สาเหตุ / วิธีดู |
|-------|----------------|
| `ImagePullBackOff` | image ไม่อยู่ใน minikube → `make images` (lab 00) |
| `CrashLoopBackOff` นานๆ | `kubectl logs -n ecom <pod>` ดู error (มัก = ต่อ DB ไม่ได้) |
| pod ค้าง `0/1` | `kubectl describe pod -n ecom <pod>` ดู Events ท้ายสุด |
| DB ไม่ขึ้น | `kubectl get pvc -n ecom` + describe statefulset |

คำสั่งช่วยจาก Makefile (รันจากโฟลเดอร์ `K8S/`):
```bash
make status          # = kubectl get all -n ecom
make logs-catalog    # = ดู log ของ catalog แบบ live
```

## 🔑 สิ่งที่ได้เรียน
- ประกอบหลาย object เป็นระบบเดียว + ลำดับการ apply
- **service discovery ข้าม service** ด้วย DNS (`http://catalog:8081`)
- Namespace แยกสภาพแวดล้อม
- พฤติกรรม startup จริง: crashloop → readiness → healthy

ไปต่อ → [Lab 06 — Ingress](../06-ingress/) (เปิดระบบสู่ภายนอกผ่าน gateway)

> 💡 อย่าเพิ่งลบระบบนี้ทิ้ง — lab 06, 07, 08 ต่อยอดจากของที่รันอยู่ตรงนี้
