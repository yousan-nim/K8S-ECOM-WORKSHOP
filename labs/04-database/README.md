# Lab 04 — Database + Storage 💾

แอป stateless (catalog/order/payment) ตายแล้วเปิดใหม่ได้สบาย — แต่ **database ห้ามข้อมูลหาย**
เราจึงต้องการ 2 อย่างใหม่:
- **PersistentVolume (PV/PVC)** — storage ถาวรที่อยู่รอด แม้ Pod ตาย
- **StatefulSet** — workload สำหรับแอปที่มี state (ชื่อ Pod คงที่ + storage ติดตัว)

## Deployment vs StatefulSet

| | Deployment | StatefulSet |
|---|---|---|
| ชื่อ Pod | สุ่ม (`catalog-7d8f-xk2`) | คงที่ (`postgres-catalog-0`) |
| Storage | แชร์/ไม่มี | แต่ละ Pod มี PVC ของตัวเอง |
| เหมาะกับ | web/API (stateless) | DB, Kafka, Redis (stateful) |

## ลงมือทำ

```bash
kubectl apply -f postgres.yaml
kubectl get statefulset,pods,pvc
# pod ชื่อ postgres-catalog-0 (เลขลงท้ายเรียงเสมอ)
# PVC ชื่อ data-postgres-catalog-0 ถูกสร้างอัตโนมัติ
```

### ทดสอบเชื่อม DB
```bash
kubectl exec -it postgres-catalog-0 -- psql -U catalog -d catalog_db -c '\l'
```

### ✨ พิสูจน์ว่าข้อมูล "ไม่หาย" เมื่อ Pod ตาย
```bash
# 1. สร้างตารางใส่ข้อมูล
kubectl exec -it postgres-catalog-0 -- psql -U catalog -d catalog_db \
  -c "CREATE TABLE demo(msg text); INSERT INTO demo VALUES('survives restart');"

# 2. ฆ่า pod ทิ้ง — StatefulSet เปิดใหม่ชื่อเดิม ผูก PVC เดิมกลับมา
kubectl delete pod postgres-catalog-0
kubectl wait --for=condition=ready pod/postgres-catalog-0 --timeout=60s

# 3. ข้อมูลยังอยู่!
kubectl exec -it postgres-catalog-0 -- psql -U catalog -d catalog_db -c "SELECT * FROM demo;"
#         msg
# ------------------
#  survives restart
```

> นี่คือพลังของ PVC + StatefulSet — ลบ Pod ข้อมูลไม่หาย เพราะ storage แยกออกจาก Pod
> (ถ้าลบ PVC ด้วยถึงจะหายจริง)

## 🔑 สิ่งที่ได้เรียน
- **PVC / volumeClaimTemplates** — ขอ storage ถาวร
- **StatefulSet** — ชื่อ Pod เสถียร + storage ติดตัว
- **Headless Service** (`clusterIP: None`) — DNS เสถียรให้ stateful pod
- `readinessProbe` แบบ `exec` (รัน `pg_isready` ในตัว)

## เก็บกวาด
```bash
kubectl delete -f postgres.yaml --ignore-not-found
kubectl delete pvc data-postgres-catalog-0 --ignore-not-found   # ลบ storage ด้วย
```

ไปต่อ → [Lab 05 — Full Stack ⭐](../05-full-stack/)
