# Vân — VM Lifecycle và phân bổ VM vào KVM Host

## Kiểm tra và lấy minh chứng

1. CloudStack → Instances → mở VM thử nghiệm.
2. Ghi lại VM UUID, Display Name, Service Offering, Host, trạng thái Running/Stopped.
3. Chụp ảnh các bước Deploy, Start, Stop và Reboot (chỉ với VM demo).
4. SSH đến đúng **Compute Node** mà CloudStack chọn; chạy:
   ```bash
   sudo virsh list --all
   ps -eo pid,comm,%cpu,%mem,args | grep -E '[q]emu-system|[q]emu-kvm'
   ```
5. SSH đến **Management Node**; lọc log theo VM UUID:
   ```bash
   sudo grep -F -C 3 '<VM-UUID>' /var/log/cloudstack/management/management.log | tail -n 80
   ```
6. Đối chiếu VM UUID, domain libvirt, hostname và thời điểm trong CloudStack Events/log.

Ví dụ domain `i-2-3-VM` là tên VM theo CloudStack/libvirt, **không phải AWS EC2 Instance ID**.

### Scheduler evidence

Một domain xuất hiện trong `virsh list` chứng minh VM đang được quản lý bởi KVM host đó. Để chứng minh *scheduling/allocation*, cần đối chiếu log/event khi deploy có timestamp và host được chọn.

| VM UUID | Offering | Host CloudStack | Domain `virsh` | Timestamp Deploy | Timestamp Running |
|---|---|---|---|---|---|
| Điền từ UI | | | | | |

Không tự điền PASS, không sửa log hoặc suy đoán host.
