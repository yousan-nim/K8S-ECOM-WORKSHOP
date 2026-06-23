# Lab 03 — ConfigMap + Secret 🔐

ใน lab 02 เรา hardcode env เต็มไปหมด → แก้ทีต้อง build ใหม่ และรหัสผ่านโผล่ในไฟล์ deployment
แก้ด้วยการแยกออกเป็น:
- **ConfigMap** — ค่า config ทั่วไป (host, port, ชื่อ DB)
- **Secret** — ข้อมูลลับ (user, password, JWT)

## ลงมือทำ

```bash
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml
kubectl apply -f deployment.yaml

kubectl get configmap catalog-config -o yaml
kubectl get secret catalog-secret -o yaml      # ค่าเป็น base64
```

ถอด base64 ดูค่าจริงของ secret:
```bash
kubectl get secret catalog-secret -o jsonpath='{.data.DB_PASSWORD}' | base64 -d; echo
```

ยืนยันว่า env เข้าไปอยู่ใน pod จริง:
```bash
POD=$(kubectl get pod -l app=catalog -o jsonpath='{.items[0].metadata.name}')
kubectl exec $POD -- printenv | grep -E 'DB_|JWT|KAFKA' | sort
```

## `envFrom` vs `env`
- `envFrom` → ดึง **ทุก key** ใน ConfigMap/Secret มาเป็น env (สั้น สะดวก)
- `env` + `valueFrom.secretKeyRef` → ดึง **ทีละ key** (คุมชื่อได้ละเอียด)

ดูได้ทั้งสองแบบในไฟล์ [deployment.yaml](deployment.yaml)

## ⚠️ เรื่องที่ต้องรู้เกี่ยวกับ Secret
- Secret ใน K8s = **base64 encode เฉยๆ ไม่ใช่ encryption** ใครอ่าน etcd ได้ก็เห็นค่า
- **อย่า commit** ค่าลับจริงลง git — งานจริงใช้ Sealed Secrets, External Secrets Operator,
  หรือ HashiCorp Vault
- จำกัดสิทธิ์ใครอ่าน Secret ได้ด้วย RBAC

## 🔑 สิ่งที่ได้เรียน
- แยก config / secret ออกจาก image (12-factor app)
- `envFrom` ดึงทั้งก้อน, `valueFrom.secretKeyRef` ดึงทีละค่า
- ข้อจำกัดด้านความปลอดภัยของ Secret

## เก็บกวาด
```bash
kubectl delete -f . --ignore-not-found
```

ไปต่อ → [Lab 04 — Database + Storage](../04-database/)
