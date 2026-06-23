# Lab 06 — Ingress 🚪

จนถึงตอนนี้ service เป็น `ClusterIP` ทั้งหมด — เข้าได้แค่จากในนอก cluster เราต้อง
`port-forward` ตลอด **Ingress** คือ HTTP router ที่เปิดระบบสู่ภายนอก พร้อมแยกเส้นทางตาม path
(บทบาทเดียวกับ nginx gateway ใน `infra/nginx/nginx.conf` ของโปรเจกต์เดิม)

> ต้องเปิด addon ก่อน (ทำไว้แล้วใน lab 00): `minikube addons enable ingress`

## ลงมือทำ

```bash
kubectl apply -f ingress.yaml
kubectl get ingress -n ecom
# รอจน column ADDRESS มี IP โผล่ (สักครู่)
```

### เรียกผ่าน Ingress
```bash
# วิธีง่ายสุดบน minikube: เปิด tunnel (ค้าง terminal นี้ไว้)
minikube tunnel        # อาจถามรหัส sudo

# อีก terminal — เรียกผ่าน path เดียว ไปได้ทุก service:
curl http://localhost/catalog/healthz      # → catalog:8081/healthz
curl http://localhost/order/healthz        # → order:8082/healthz
curl http://localhost/payment/healthz      # → payment:8083/healthz
```

> ทางเลือก (ไม่ต้อง tunnel): ใช้ IP ของ minikube ตรงๆ
> ```bash
> IP=$(minikube ip)
> curl http://$IP/catalog/healthz
> ```

## เรื่อง rewrite-target (จุดที่งง)
Service ของเรามอง route ที่ `/healthz` ไม่ใช่ `/catalog/healthz`
- regex `/catalog(/|$)(.*)` แตก path เป็น 2 กลุ่ม: กลุ่ม `$2` = ส่วนหลัง `/catalog`
- annotation `rewrite-target: /$2` ส่งเฉพาะ `/healthz` เข้า service

นี่คือสิ่งเดียวกับที่ nginx เดิมทำด้วย `rewrite ^/catalog/(.*)$ /$1 break;`

## Service types สรุป
| Type | เข้าถึงจากไหน | ใช้เมื่อ |
|------|--------------|----------|
| ClusterIP | ภายใน cluster | service คุยกันเอง (default) |
| NodePort | `<nodeIP>:30000+` | เทสเร็วๆ |
| LoadBalancer | cloud LB → internet | เปิด service เดี่ยวสู่ภายนอก (บน cloud) |
| **Ingress** | 1 ประตู หลาย path/host | **เว็บจริง** — routing + TLS รวมศูนย์ |

## 🔑 สิ่งที่ได้เรียน
- Ingress + IngressClass + ingress-nginx controller
- path-based routing + `rewrite-target`
- ความต่างของ ClusterIP / NodePort / LoadBalancer / Ingress

## เก็บกวาด
```bash
kubectl delete -f ingress.yaml --ignore-not-found
```

ไปต่อ → [Lab 07 — Probes & Rollout](../07-probes-rollout/)
