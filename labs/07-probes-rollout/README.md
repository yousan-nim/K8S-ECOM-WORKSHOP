# Lab 07 — Probes & Rollout 🩺🔄

Lab นี้ใช้ระบบที่รันอยู่จาก lab 05 (namespace `ecom`) เป็นเรื่องการทำให้ deploy แล้ว
"ไม่ล่ม" และแก้ไขได้อย่างปลอดภัย

---

## ส่วนที่ 1 — Probes (health check 3 แบบ)

K8s เช็คสุขภาพ container ด้วย probe 3 ชนิด — ของเราตั้ง liveness/readiness ไว้แล้วใน lab 05:

| Probe | ถาม | ถ้า fail |
|-------|-----|----------|
| **livenessProbe** | "ยังไม่ตาย/ไม่ค้างใช่ไหม?" | **restart** container |
| **readinessProbe** | "พร้อมรับ traffic หรือยัง?" | ถอดออกจาก Service (ไม่ส่ง traffic) แต่ไม่ restart |
| **startupProbe** | "บูตเสร็จหรือยัง?" (แอปบูตช้า) | กัน liveness ไม่ให้ฆ่าตอนกำลังบูต |

ดูว่ามันทำงานยังไง — แอป catalog ตอบ `/readyz` ตามสถานะ DB:
```bash
# ดู event readiness/liveness
kubectl describe pod -n ecom -l app=catalog | grep -A3 -i 'liveness\|readiness'

# ลองทำ readiness พังด้วยการดับ DB → ดู catalog หลุดจาก endpoints
kubectl scale statefulset/postgres-catalog -n ecom --replicas=0
sleep 20
kubectl get endpoints catalog -n ecom        # endpoint หาย/ลดลง (pod not ready)
kubectl get pods -n ecom -l app=catalog       # READY 0/1 แต่ "ไม่ถูก restart" (เพราะ liveness ยัง ok)

# กู้คืน
kubectl scale statefulset/postgres-catalog -n ecom --replicas=1
```

ตัวอย่าง `startupProbe` (ดู [startup-probe-patch.yaml](startup-probe-patch.yaml)) — ใช้กับแอปที่บูตช้า

---

## ส่วนที่ 2 — Rolling Update (อัปเดตแบบไม่ล่ม)

Deployment อัปเดต Pod **ทีละชุด** ของเก่ายังรับ traffic จนของใหม่พร้อม → ผู้ใช้ไม่เจอ downtime

```bash
# ดู strategy ปัจจุบัน (ค่า default = RollingUpdate)
kubectl get deploy catalog -n ecom -o jsonpath='{.spec.strategy}{"\n"}'

# จำลองอัปเดตเวอร์ชันใหม่ (ที่นี่แค่เปลี่ยน env เพื่อ trig การ rollout)
kubectl set env deployment/catalog -n ecom APP_VERSION=v2

# ดู rollout เกิดทีละ pod
kubectl rollout status deployment/catalog -n ecom
kubectl get pods -n ecom -l app=catalog -w     # เห็นตัวใหม่ขึ้น ตัวเก่าค่อยๆ ถูกแทน
```

> ในงานจริงคุณจะ build image `:v2` แล้ว:
> ```bash
> kubectl set image deployment/catalog -n ecom catalog=ecom/catalog-service:v2
> ```

### ดูประวัติ + Rollback ⏪
```bash
kubectl rollout history deployment/catalog -n ecom

# ย้อนกลับเวอร์ชันก่อนหน้า (ของจริงช่วยชีวิตตอน deploy พัง)
kubectl rollout undo deployment/catalog -n ecom

# ย้อนไป revision เจาะจง
kubectl rollout undo deployment/catalog -n ecom --to-revision=1
```

### จำลอง deploy พัง แล้ว rollback
```bash
# ตั้ง image ที่ไม่มีจริง → rollout จะค้าง (แต่ของเก่ายังรันอยู่ ไม่ล่ม!)
kubectl set image deployment/catalog -n ecom catalog=ecom/catalog-service:does-not-exist
kubectl rollout status deployment/catalog -n ecom --timeout=30s   # จะ time out
kubectl get pods -n ecom -l app=catalog                          # ตัวใหม่ ImagePullBackOff

# กู้คืน
kubectl rollout undo deployment/catalog -n ecom
kubectl rollout status deployment/catalog -n ecom                # กลับมา healthy
```

> 👀 สังเกตว่าระหว่าง rollout พัง **ของเก่ายังให้บริการอยู่** — `maxUnavailable` กันไม่ให้
> ของเก่าตายก่อนของใหม่พร้อม นี่คือเหตุผลที่ rolling update ปลอดภัย

## 🔑 สิ่งที่ได้เรียน
- probe 3 ชนิด + พฤติกรรมเมื่อ fail (restart vs ถอดจาก endpoints)
- RollingUpdate strategy (`maxSurge` / `maxUnavailable`)
- `rollout status / history / undo` — เครื่องมือกู้ชีพตอน deploy พัง

ไปต่อ → [Lab 08 — Autoscaling](../08-autoscaling/)
