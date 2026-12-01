# Vân — Cấu hình Zone, Pod, Cluster, Host

Đối chiếu trong CloudStack UI, không tạo lại hạ tầng đang hoạt động.

1. **Infrastructure → Zones:** Zone Advanced Networking.
2. **Pods:** Gateway/Reserved System IP phù hợp overlay.
3. **Clusters:** Hypervisor KVM và kiến trúc x86_64.
4. **Hosts:** Xác nhận host ở trạng thái Up, có thể có nhiều node.
5. **Storage:** Kiểm tra Primary và Secondary Storage.
6. **System VMs:** Kiểm tra trạng thái SSVM, CPVM và Virtual Router nếu có.

Thông số thiết kế bàn giao từ Mai:

| Thuộc tính | Giá trị |
|---|---|
| Bridge Management, Storage, Public | `cloudbr0` |
| Bridge Guest | `cloudbr1` |
| Subnet overlay | `192.168.56.0/24` |
| Pod / Public gateway | `192.168.56.1` |
| Reserved system IP | `192.168.56.50–192.168.56.99` |
| Public range | `192.168.56.100–192.168.56.149` |
| Guest VLAN range | `100–200` (đối chiếu hoạt động thực tế) |
| KVM Host 1 / 2 | `192.168.56.11` / `192.168.56.12` (nếu có) |
| Primary Storage | `10.20.10.10:/export/primary`, scope Cluster |
| Secondary Storage | `10.20.10.10:/export/secondary` |

**Bằng chứng:** ảnh màn hình Zone, Pod, Cluster, Host Up, Storage và System VM. Đây là checklist, chưa phải kết quả đo thực nghiệm.
