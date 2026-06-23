# Lab 01 — Pod 🫛

**Pod** คือหน่วยที่เล็กที่สุดที่ K8s รันได้ — เป็นกล่องที่ห่อ container ของเรา (catalog service)
1 Pod แชร์ network + storage ให้ container ข้างใน ปกติ **1 Pod = 1 container**

## ลงมือทำ

```bash
# สร้าง pod จากไฟล์ (declarative)
kubectl apply -f pod.yaml

# ดู pod
kubectl get pods
# NAME      READY   STATUS    RESTARTS   AGE
# catalog   1/1     Running   0          10s
```

### ดูรายละเอียด + debug
```bash
kubectl describe pod catalog     # ดู events, image, env, ทำไมไม่ขึ้น
kubectl logs catalog             # log ของแอป
kubectl logs -f catalog          # log แบบ live (Ctrl+C ออก)
```

### เข้าถึงแอป (port-forward)
Pod มี IP แต่เข้าจากเครื่องเราตรงๆ ไม่ได้ ต้อง forward port ออกมา:
```bash
kubectl port-forward pod/catalog 8081:8081
# เปิดอีก terminal:
curl localhost:8081/healthz     # ควรได้ 200 ok
```

### พิสูจน์ว่า Pod "ชั่วคราว" (ephemeral)
```bash
kubectl delete pod catalog
kubectl get pods                # หายไปเลย — ไม่มีใครเปิดให้ใหม่!
```

> 👉 นี่คือจุดอ่อนของ Pod เดี่ยวๆ: ตายแล้วหาย, scale ไม่ได้, อัปเดตยาก
> **Lab ต่อไปจะแก้ด้วย Deployment** ที่คอยเปิด Pod ให้ครบจำนวนเสมอ

## 🔑 สิ่งที่ได้เรียน
- โครงสร้าง YAML: `apiVersion / kind / metadata / spec`
- `labels` ติดป้ายให้ object (สำคัญมากใน lab ต่อๆ ไป)
- `env` ใส่ค่า config ผ่าน environment variable
- `kubectl apply / get / describe / logs / port-forward / delete`

## เก็บกวาด
```bash
kubectl delete -f pod.yaml --ignore-not-found
```

ไปต่อ → [Lab 02 — Deployment + Service](../02-deployment-service/)
