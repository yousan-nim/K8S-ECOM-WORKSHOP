# Lab 02 — Deployment + Service 🎯

สองอย่างนี้คือคู่หูที่คุณจะใช้บ่อยที่สุดในงานจริง
- **Deployment** = คอยรักษาให้มี Pod ครบจำนวนเสมอ + จัดการอัปเดต/ย้อนเวอร์ชัน
- **Service** = ที่อยู่ถาวรบน network ที่ชี้ไปยังกลุ่ม Pod (เพราะ Pod IP เปลี่ยนตลอด)

## ลงมือทำ

```bash
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml

kubectl get deploy,rs,pods
# จะเห็น: 1 deployment → 1 replicaset → 3 pods
```

### ✨ ของวิเศษข้อ 1: self-healing
ลบ pod ทิ้ง 1 ตัว แล้วดูว่า Deployment เปิดใหม่ให้ทันที:
```bash
kubectl get pods                     # จดชื่อ pod สักตัว
kubectl delete pod <ชื่อ-pod>
kubectl get pods                     # มีตัวใหม่ขึ้นมาแทน — ครบ 3 เสมอ!
```

### ✨ ของวิเศษข้อ 2: scale ง่ายมาก
```bash
kubectl scale deployment catalog --replicas=5
kubectl get pods                     # กลายเป็น 5 ตัว

# หรือแก้ replicas ในไฟล์ แล้ว apply ใหม่ (วิธีที่แนะนำ — declarative)
```

### Service กระจาย traffic ให้ทั้ง 3 ตัว
```bash
kubectl get svc catalog
kubectl port-forward svc/catalog 8081:8081
# อีก terminal:
curl localhost:8081/healthz          # request วิ่งไปหา pod ตัวใดตัวหนึ่งใน 3 ตัว
```

### DNS ภายใน cluster 🌐
Pod อื่นเรียก service นี้ได้ด้วยชื่อ ผ่าน DNS ในตัวของ K8s:
```bash
# เปิด pod ชั่วคราวมาทดสอบเรียกข้าม service
kubectl run tester --rm -it --image=curlimages/curl --restart=Never -- \
  curl -s http://catalog:8081/healthz
```
ชื่อเต็มคือ `catalog.default.svc.cluster.local` (`<service>.<namespace>.svc.cluster.local`)

## 🔑 สิ่งที่ได้เรียน
- `replicas` + self-healing + `kubectl scale`
- Deployment → ReplicaSet → Pod (สามชั้น)
- Service ชนิด **ClusterIP** + การเรียกผ่านชื่อ (service discovery / DNS)
- **selector ↔ labels** คือกาวที่เชื่อม Service กับ Pod

## เก็บกวาด
```bash
kubectl delete -f . --ignore-not-found
```

ไปต่อ → [Lab 03 — ConfigMap + Secret](../03-config-secret/)
