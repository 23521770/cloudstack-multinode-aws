# Vân — Functional testing / Provisioning time

Chỉ ghi PASS sau khi kiểm tra có bằng chứng.

| ID | Test | Minh chứng | Trạng thái |
|---|---|---|---|
| F01 | Management UI HTTP 200 | curl output | Chưa đo |
| F02 | MySQL và CloudStack active | systemctl | Chưa đo |
| F03 | KVM Host Up | CloudStack Infrastructure screenshot | Chưa đo |
| F04 | VM Deploy từ template + offering | UI/Events | Chưa đo |
| F05 | VM Start/Stop/Reboot | UI trạng thái trước/sau | Chưa đo |
| F06 | Guest VM có trên đúng Compute Node | virsh list --all | Chưa đo |
| F07 | CPU/RAM/Storage monitoring | htop/top/free/df | Chưa đo |
| F08 | Provisioning time | 2 timestamp + đơn vị giây | Chưa đo |

**Cách đo F08**:

- `t_start`: khi CloudStack nhận request Deploy (hoặc lúc gửi API; ghi rõ lựa chọn).
- `t_running`: khi VM thành trạng thái `Running`.
- `T_provision = t_running - t_start` giây. Dùng cùng timezone và đồng bộ đồng hồ NTP.
- Đo ít nhất ba lượt nếu báo cáo kết quả trung bình; lưu từng số liệu. `Running` không có nghĩa guest OS đã sẵn sàng SSH.

Không đưa log thô có token, password, API key lên repo công khai.
