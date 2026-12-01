# Kiến trúc AWS và CloudStack — phần tổng hợp của Vân

**File cấu hình tham chiếu:** [architecture-config.yaml](../../aws/van/architecture-config.yaml)

Đây là bản mô tả *kiến trúc và inventory* có thể đọc bằng YAML, không phải cấu hình triển khai tự động. Giá trị `*_planned` chỉ kế hoạch theo bàn giao, không xác nhận đang hoạt động.

```text
                         AWS VPC 10.20.0.0/16 (ap-southeast-1)
     +-------------------------------------------------------------------+
     | Public subnet 10.20.1.0/24 : Internet Gateway / NAT Gateway      |
     |                                                                   |
     | Private subnet 10.20.10.0/24                                      |
     |   Management 10.20.10.10                                         |
     |    - Apache CloudStack 4.23 + MySQL 8                             |
     |    - NFS primary/secondary exports                                |
     |                                                                   |
     | Compute subnet 10.20.20.0/24                                      |
     |   kvm-host-1 10.20.20.11                                         |
     |   kvm-host-2 10.20.20.12 (trạng thái cần kiểm chứng)               |
     |                                                                   |
     | EICE --> SSH port 22 (private instances)                          |
     +-------------------------------------------------------------------+
                               |
             VXLAN UDP 4789 (triển khai bởi Mai/TV2)
                               |
            192.168.56.0/24: cloudbr0 (VNI 100), cloudbr1 (VNI 200)
            Management .10 / Gateway .1 / Host1 .11 / Host2 .12 (kế hoạch)
```

## Vai trò từng lớp

1. **AWS:** VPC, 3 subnet, route/NAT, security groups, EICE; Management EC2 và Compute EC2.
2. **Management:** CloudStack Management + MySQL, giao diện nội bộ TCP 8080; NFS exports nằm tại `10.20.10.10`.
3. **Compute:** KVM + libvirt + CloudStack Agent, chạy các guest VM do CloudStack quản lý.
4. **Overlay:** Network bridge/VXLAN của Mai; Pod/Public/Guest của CloudStack dựa trên mạng overlay.
5. **CloudStack:** Zone Advanced, Pod, Cluster KVM, Host, Storage, Service Offering, VM lifecycle.

## Phân biệt phần thực hiện

- **Vân:** xây dựng/ghi nhận kiến trúc AWS, Management/MySQL, cấu hình logic Zone/Pod/Cluster, quản lý VM và minh chứng scheduler, monitoring/test.
- **Mai:** compute subnet, AWS SG bổ sung, VXLAN, NFS, KVM Host 1.
- **Đan:** KVM Host 2, IAM, API automation, Cost Audit (theo bảng phân công).

## Kiểm tra thực tế

```bash
# Laptop/PowerShell với AWS CLI đã login:
bash aws/van/audit-architecture.sh

# Management EC2 (Ubuntu):
bash management/van/check-management.sh

# Compute EC2 (Ubuntu):
sudo virsh list --all
```

Tham khảo tài liệu mạng chi tiết: [aws/network-design.md](../../aws/network-design.md). Không dùng file YAML như Terraform hay lệnh triển khai; không copy secret vào GitHub.
