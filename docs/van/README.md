# TV1 – Vân: AWS, Management, CloudStack và kiểm thử

Phần việc theo bảng phân công: AWS architecture, Management + MySQL, Zone/Pod/Cluster, VM lifecycle và scheduler, monitoring, functional testing.

| Giai đoạn | Nội dung | Tài liệu/kiểm tra |
|---|---|---|
| AWS setup | VPC, EC2 Management, subnet và SG | `aws/van/audit-architecture.sh` |
| Management | CloudStack 4.23 + MySQL | `management/van/check-management.sh` |
| CloudStack infra | Zone, Pod, Cluster, Hosts | `cloudstack/van/infrastructure-checklist.md` |
| VM | Lifecycle, chọn host, libvirt | `cloudstack/van/vm-host-evidence.md` |
| Monitoring | CPU, RAM, Storage | `monitoring/van/capture-resources.sh` |
| Testing | Functional tests, provisioning time | `tests/van/functional-checklist.md` |

Tài liệu này ghi nhận runbook và script kiểm tra; không khẳng định tất cả các bài thử đã chạy thành công. Các phần VXLAN, NFS, KVM Host 1 do Mai thực hiện được giữ tại thư mục hiện có.

**Bảo mật:** không commit key PEM, AWS credentials, API secrets, mật khẩu, `db.properties`, `/etc/cloudstack/management/key` hoặc dump MySQL. Không dùng các script kiểm tra để tạo lại database.
