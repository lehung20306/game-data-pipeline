# Chạy Airflow bằng Docker Compose

Chạy các lệnh từ thư mục gốc của repo. Container dùng file `.env` hiện có
và `game_ads_transform/profiles.yml` với target `prod`. Nó đọc Google
Application Default Credentials từ đường dẫn mặc định của gcloud trên máy.
Nếu file nằm ở nơi khác, đặt `GCP_ADC_FILE` thành đường dẫn tuyệt đối đến file.

```bash
AIRFLOW_UID="$(id -u)" docker compose up -d --build
```

Mở <http://localhost:8080> và đăng nhập bằng user `admin`. Chạy lệnh sau
trong terminal cá nhân để xem mật khẩu Airflow đã sinh.

```bash
docker compose exec airflow cat /opt/airflow/simple_auth_manager_passwords.json.generated
```

Trong UI, mở `marketing_daily`, bật DAG và bấm **Trigger** với `run_date`
phù hợp. Pipeline ghi vào `bronze`, `silver` và `gold` trên BigQuery.
Compose hiện tắt chạy theo lịch để bạn chủ động chọn lượt ghi dữ liệu.

Dừng container bằng `docker compose stop`. Volume `airflow_data` lưu
mật khẩu, log và lịch sử DAG. Lịch sử từ Airflow chạy qua Conda nằm trong
database riêng.
