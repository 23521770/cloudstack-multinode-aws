# Vân — Management Server + MySQL

Thông số được ghi nhận trong quá trình triển khai, **không xác nhận trạng thái hiện tại**:

- AWS region: `ap-southeast-1`; Management EC2 `i-0b61446ae8869c97c`, private IP `10.20.10.10`.
- Ubuntu 24.04 LTS; MySQL 8; Apache CloudStack Management `4.23.0.0`.
- Hai database dịch vụ: `cloud` và `cloud_usage`.
- URL nội bộ `http://127.0.0.1:8080/client/` từng trả HTTP 200.

### Kiểm tra sau khi Start EC2

```bash
sudo systemctl status mysql --no-pager
sudo systemctl status cloudstack-management --no-pager
sudo ss -lntp | grep -E ':(3306|8080|8250)'
curl -I --max-time 15 http://127.0.0.1:8080/client/
sudo tail -n 30 /var/log/cloudstack/management/management.log
```

Để truy cập UI từ laptop, tạo AWS EICE SSH tunnel đến port 22 rồi SSH local forward port 8080. Không mở 8080 ra public internet.

**Không thực hiện lại** `cloudstack-setup-databases --force-recreate` trên hệ thống đã có database. Không đưa `db.properties`, file encryption key, SSH keys, password hay MySQL dumps lên GitHub.
