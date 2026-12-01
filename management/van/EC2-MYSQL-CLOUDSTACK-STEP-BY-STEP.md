# Vân — Từng lệnh cấu hình EC2 Management, MySQL 8 và CloudStack 4.23

> **Phạm vi:** runbook cho **cài mới từ Ubuntu 24.04 LTS**, không được chạy nguyên bộ trên Management EC2 đã có CloudStack/MySQL. Management đang ghi nhận trong project: `i-0b61446ae8869c97c` / `10.20.10.10`. Không chạy `cloudstack-setup-databases` trên DB đang có.  
> **Thành phần khác:** VXLAN/NFS thuộc phần Mai, không tự ý thay đổi.  
> **Nguồn:** [Apache CloudStack 4.23 Management installation](https://docs.cloudstack.apache.org/en/latest/installguide/management-server/) và [Database installation](https://docs.cloudstack.apache.org/en/latest/installguide/management-server/_database.html).

## A. EC2 trong AWS Console (tạo mới, có phát sinh phí)

1. Region: `ap-southeast-1` (Singapore).
2. EC2 → Launch instance → Name: `cloudstack-management`.
3. AMI: **Ubuntu Server 24.04 LTS 64-bit x86**, chọn image ID thực tế tại Region.
4. Instance type: `m7i-flex.large` (2 vCPU/8 GiB trong lab; kiểm tra phí và hạn mức trước khi chọn).
5. Key pair: tạo/chọn key pair **của bạn**, tải `.pem` và lưu riêng; tuyệt đối không commit.
6. VPC: `cloudstack-vpc`; subnet: `cloudstack-private` `10.20.10.0/24`.
7. Private IP: `10.20.10.10` **chỉ khi địa chỉ còn trống**; Auto-assign public IP: **Disable**.
8. Security group: `cloudstack-mgmt-sg` (kiểm tra quyền SSH qua EICE, SSH từ compute, traffic overlay/NFS theo thiết kế).
9. Storage: `100 GiB gp3` theo cấu hình lab; bật termination protection; xem Billing/Budgets.
10. Launch, ghi EC2 instance ID. **Không tạo EC2 thứ hai trùng IP với EC2 đang chạy**.

### Kiểm tra từ Windows PowerShell (AWS CLI đã đăng nhập)

```powershell
aws sts get-caller-identity
aws ec2 describe-instances --region ap-southeast-1 --filters "Name=private-ip-address,Values=10.20.10.10" --query "Reservations[].Instances[].{ID:InstanceId,State:State.Name,Type:InstanceType,IP:PrivateIpAddress,AMI:ImageId}" --output table
aws ec2 describe-subnets --region ap-southeast-1 --filters "Name=tag:Name,Values=cloudstack-private" --query "Subnets[].{ID:SubnetId,CIDR:CidrBlock,VpcId:VpcId}" --output table
aws ec2 describe-security-groups --region ap-southeast-1 --filters "Name=group-name,Values=cloudstack-mgmt-sg" --query "SecurityGroups[].{ID:GroupId,VpcId:VpcId}" --output table
```

### SSH qua EICE (PowerShell)

Chỉ dùng EC2 ID thật của Management. Hai cửa sổ PowerShell sau phải mở đồng thời.

**PowerShell 1 — tạo EICE tunnel đến SSH port 22:**
```powershell
aws login
aws ec2-instance-connect open-tunnel `
 --instance-id i-0b61446ae8869c97c `
 --instance-connect-endpoint-id eice-0077f42d9120adde4 `
 --remote-port 22 --local-port 10022 `
 --region ap-southeast-1
```

**PowerShell 2 — mở SSH shell và chuyển tiếp UI port 8080:**
```powershell
ssh -i "C:\\duong-dan-rieng\\cloudstack-management-key.pem" `
 -p 10022 -L 18080:127.0.0.1:8080 `
 ubuntu@127.0.0.1
```

Chỉ chấp nhận SSH host key sau khi đã xác minh fingerprint máy; thay đường dẫn PEM. Browser máy cá nhân: `http://127.0.0.1:18080/client/`. Nếu EC2 ID thay đổi, sửa ID trong lệnh.

## B. Cấu hình OS trên **Ubuntu Management EC2**

**Terminal SSH trong Ubuntu:**
```bash
hostname
hostname -I
cat /etc/os-release
lscpu | head -n 20
free -h
lsblk
sudo hostnamectl set-hostname cloudstack-management
sudo timedatectl set-timezone UTC
sudo apt update
sudo apt install -y curl wget ca-certificates gnupg chrony
sudo systemctl enable --now chrony
timedatectl status
```

> Tại đây có thể dừng và chuyển sang phần F nếu Management EC2 đã được cài từ trước.

## C. Cài MySQL 8 — **chỉ cài mới**

```bash
sudo apt install -y mysql-server
mysql --version
sudo systemctl enable --now mysql
sudo systemctl is-active mysql
```

**Chỉ khi máy mới chưa có cấu hình CloudStack/MySQL riêng**, tạo file cấu hình `/etc/mysql/conf.d/cloudstack.cnf`. Nếu đã có file cấu hình MySQL ở `mysql.conf.d`, tránh trùng tham số — kiểm tra trước.

```bash
sudo tee /etc/mysql/conf.d/cloudstack.cnf > /dev/null <<'EOF'
[mysqld]
server-id=1
innodb_rollback_on_timeout=1
innodb_lock_wait_timeout=600
max_connections=350
log_bin=mysql-bin
binlog_format=ROW
EOF
sudo systemctl restart mysql
sudo systemctl is-active mysql
sudo mysql -e "SELECT VERSION();"
sudo mysql -e "SHOW VARIABLES LIKE 'binlog_format';"
sudo mysql -e "SHOW VARIABLES LIKE 'server_id';"
```

**Bảo mật:** để MySQL dùng local socket/localhost trên cùng Management EC2; không mở TCP 3306 ra Internet.

## D. Cài Apache CloudStack Management 4.23 — **chỉ cài mới**

```bash
echo 'deb https://download.cloudstack.org/ubuntu noble 4.23' | sudo tee /etc/apt/sources.list.d/cloudstack.list
wget -O - https://download.cloudstack.org/release.asc | sudo tee /etc/apt/trusted.gpg.d/cloudstack.asc > /dev/null
sudo apt update
apt-cache policy cloudstack-management
sudo apt install -y cloudstack-management
java -version
dpkg-query -W cloudstack-management
```

Repo trên là **community-provided convenience packages** theo tài liệu Apache CloudStack. Xác nhận version `4.23.x` sau khi cài.

## E. Khởi tạo database CloudStack — **CHỈ CHO EC2/DB MỚI TRỐNG**

**CẢNH BÁO:** môi trường CloudStack trong project đã có schemas `cloud` và `cloud_usage`. KHÔNG chạy phần E trên node đó. Không chạy `--force-recreate`.

Đầu tiên xác minh chỉ trên máy **định dùng để cài mới**:
```bash
sudo mysql -N -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME IN ('cloud','cloud_usage');"
```

**Nếu ra bất kỳ dòng nào:** dừng ở đây; chuyển phần F.

Ở MySQL mới, tạo account triển khai riêng, chỉ sử dụng cục bộ. Dùng prompt MySQL tương tác để không đưa password vào shell history:

```bash
sudo mysql
```

Trong prompt `mysql>`, nhập (thay chuỗi placeholder bằng mật khẩu mạnh, không commit):
```sql
CREATE USER 'cloudsetup'@'localhost' IDENTIFIED BY 'REPLACE_WITH_STRONG_PASSWORD';
GRANT ALL PRIVILEGES ON *.* TO 'cloudsetup'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EXIT;
```

**Lưu ý**: người triển khai DB được cấp quyền cao tạm thời. Sau khi setup xong cần thu hồi hoặc xóa account đó nếu không còn dùng.

Lấy hai encryption keys từ môi trường cài mới; giữ riêng, không đẩy vào Git. Có thể dùng shell variable thay vì chèn vào history:

```bash
read -rsp "CloudStack DB password (NEW DB ONLY): " CLOUD_DB_PASS; echo
read -rsp "cloudsetup deploy password: " DEPLOY_PASS; echo
MGMT_KEY="$(openssl rand -hex 32)"
DB_KEY="$(openssl rand -hex 32)"
umask 077
# WARNING: verify database is empty before running.
sudo cloudstack-setup-databases "cloud:${CLOUD_DB_PASS}@localhost" \
  "--deploy-as=cloudsetup:${DEPLOY_PASS}" -e file -m "$MGMT_KEY" -k "$DB_KEY" -i 10.20.10.10
```

**Quan trọng:** một số password chứa ký tự đặc biệt `@`, `:` có thể bị parser của setup CLI hiểu sai. Trong môi trường lab, dùng mật khẩu sinh mạnh gồm chữ/số cho bước này; password không được đưa lên Git. Secrets vẫn được truyền qua command arguments và có thể xuất hiện trong process listing hoặc audit; chỉ thực hiện ở máy bạn kiểm soát. Không đưa output có secrets vào báo cáo.

Sau khi **setup thành công**, lưu hai key ở secret storage ngoài EC2 và kiểm thử khôi phục; không dựa duy nhất vào shell variable:
```bash
# Back up keys via a secure secret store / approved password manager; do not echo/commit.
unset CLOUD_DB_PASS DEPLOY_PASS MGMT_KEY DB_KEY
```

**Chỉ trên EC2 mới**:
```bash
sudo cloudstack-setup-management --systemvm-templates kvm-x86_64
sudo systemctl enable --now cloudstack-management
```

Kiểm tra account triển khai còn cần không trước khi thu hồi quyền.

## F. Kiểm tra dịch vụ, phiên bản và giao diện — **an toàn trên node hiện hữu**

```bash
hostname
sudo systemctl status mysql --no-pager
sudo systemctl status cloudstack-management --no-pager
sudo ss -lntp | grep -E ':(3306|8080|8250)\b'
curl -I --max-time 15 http://127.0.0.1:8080/client/
sudo mysql -N -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME IN ('cloud','cloud_usage');"
sudo tail -n 40 /var/log/cloudstack/management/management.log
```

Trên Management đã có DB, chỉ cần phần kiểm tra F. Nếu `curl` chưa trả HTTP 200, xem `journalctl -u cloudstack-management` và `management.log` sau khi dịch vụ khởi động, đừng reset database/password/keys theo phỏng đoán.

## G. Ảnh minh chứng báo cáo

1. EC2 Management instance ID/type, Private IP, trạng thái.
2. Ubuntu `hostname -I`, `lscpu`, `free -h`.
3. MySQL `systemctl status` / version.
4. CloudStack `dpkg-query` và `systemctl status`.
5. `curl -I .../client/` HTTP 200 và giao diện qua SSH forward.
6. Chỉ chọn log liên quan VM khi có UUID/timestamp để chứng minh provisioning; không đăng log chứa secret.

## Mở rộng

- Storage NFS / VXLAN: xem tài liệu và script của **Mai**, không trộn các lệnh vào runbook Management của Vân.
- Zone, Pod, Cluster, Host: [infrastructure-checklist](../../cloudstack/van/infrastructure-checklist.md).
- AWS inventory read-only: `bash aws/van/audit-architecture.sh`.
