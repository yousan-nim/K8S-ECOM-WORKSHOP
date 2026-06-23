# Lab 08 — Autoscaling (HPA) 📈

**HorizontalPodAutoscaler (HPA)** = เพิ่ม/ลดจำนวน Pod อัตโนมัติตาม load
(แนวนอน = เพิ่ม "จำนวน" pod / แนวตั้ง = เพิ่ม "ขนาด" pod ซึ่งคือ VPA คนละตัว)

## เงื่อนไขที่ต้องมี
- `metrics-server` ทำงาน (lab 00: `minikube addons enable metrics-server`)
- container มี `resources.requests.cpu` — HPA คิด % จากค่านี้ (lab 05 ใส่ไว้แล้ว = `50m`)

ตรวจว่า metrics พร้อม:
```bash
kubectl top pods -n ecom        # ต้องเห็นตัวเลข CPU/MEM (ถ้า error ให้รอ ~1 นาที)
```

## ลงมือทำ

```bash
kubectl apply -f hpa.yaml
kubectl get hpa -n ecom
# NAME      REFERENCE            TARGETS   MINPODS  MAXPODS  REPLICAS
# catalog   Deployment/catalog   2%/50%    2        10       2
```

### ยิง load ให้ CPU พุ่ง
```bash
# เปิด pod ยิง request รัวๆ ใส่ catalog (ค้าง terminal นี้ไว้)
kubectl run loadgen -n ecom --rm -it --image=busybox --restart=Never -- \
  sh -c 'while true; do wget -q -O- http://catalog:8081/readyz; done'
```

### ดู HPA ขยาย pod (อีก terminal)
```bash
kubectl get hpa -n ecom -w        # TARGETS จะพุ่งเกิน 50% → REPLICAS ค่อยๆ เพิ่ม
kubectl get pods -n ecom -l app=catalog -w   # เห็น pod catalog เพิ่มขึ้นเรื่อยๆ
```

หยุด loadgen (Ctrl+C ใน terminal แรก) แล้วรอ — HPA จะ **ค่อยๆ ลด** pod กลับมา
(มี cooldown กันแกว่ง ~5 นาที จึงลดช้ากว่าตอนเพิ่ม)

## อ่านค่า HPA
```bash
kubectl describe hpa catalog -n ecom     # ดู events: SuccessfulRescale + เหตุผล
```

## หมายเหตุ production
- ใช้ได้กับ metric อื่นนอกจาก CPU: memory, custom metrics (เช่น req/s), external metrics
- ระดับ cluster: **Cluster Autoscaler** เพิ่ม "จำนวน node" เมื่อ pod ไม่มีที่ลง
- รวม HPA + PodDisruptionBudget + resource requests/limits = ระบบยืดหยุ่นและเสถียร

## 🔑 สิ่งที่ได้เรียน
- HPA scale ตาม CPU utilization
- ความสำคัญของ `resources.requests` ต่อ autoscaling
- ความต่าง HPA (pod) / VPA (ขนาด) / Cluster Autoscaler (node)

## เก็บกวาด
```bash
kubectl delete -f hpa.yaml --ignore-not-found
```

ไปต่อ → [Lab 99 — Cleanup](../99-cleanup/)
