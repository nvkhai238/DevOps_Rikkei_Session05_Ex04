# Ex04 - Xác minh Hibernate DDL-Auto

Thư mục này là `/quickbite-project/` (tiếp nối Ex03: `.env` + [docker-compose.yml](docker-compose.yml)). Thay đổi duy nhất: bật `ddl-auto: update` trong `application.yml` của cả 4 service.

```yaml
spring:
  jpa:
    hibernate:
      ddl-auto: update
```

## Cơ chế

Khi khởi động, Hibernate quét các class `@Entity`, so sánh với schema hiện có trong database và chạy `CREATE TABLE` / `ALTER TABLE ... ADD COLUMN` cho phần còn thiếu. `update` không xóa bảng, cột hay dữ liệu, nên chạy lại container nhiều lần vẫn giữ dữ liệu (khác `create` / `create-drop`). Nếu không khai báo, Spring Boot mặc định `none` với database không nhúng (như PostgreSQL), đó là lý do ở Ex02/Ex03 database vẫn trống.

| Service | Entity | Bảng được tạo | Database |
|---|---|---|---|
| user-service | `User`, `UserAddress`, `UserWallet` | `users`, `user_addresses`, `user_wallets` | `quickbite_user_db` |
| restaurant-service | `Restaurant` | `restaurants` | `quickbite_restaurant_db` |
| order-service | `Order` | `orders` | `quickbite_order_db` |
| notification-service | `Notification` | `notifications` | `quickbite_notification_db` |

```mermaid
erDiagram
  users ||--o{ user_addresses : "user_id"
  users ||--|| user_wallets : "user_id"
  users {
    bigint id PK
    varchar email
    varchar full_name
    timestamp created_at
  }
  user_addresses {
    bigint id PK
    bigint user_id FK
    varchar street
    varchar city
  }
  user_wallets {
    bigint id PK
    bigint user_id FK
    numeric balance
  }
```

Production thường dùng `validate` kết hợp công cụ migration (Flyway, Liquibase) để thay đổi schema có kiểm soát; `update` phù hợp cho môi trường dev và bài thực hành này.

## Chạy

```bash
cp .env.example .env          # điền mật khẩu thật
./setup-db.sh                 # quickbite-net + quickbite-db + 4 database (tiền đề Session 4)
for s in *-service; do (cd $s && ./gradlew bootJar); done
docker compose up -d --build
docker exec -it quickbite-db psql -U postgres -d quickbite_user_db -c "\dt"
```

## Kết quả

Chạy trong container Ubuntu 24.04 (Docker 29). Log đầy đủ (gồm cả quá trình build): [run-output.txt](run-output.txt).

![table_generation](table_generation.png)

Database `quickbite_user_db` có đủ 3 bảng `users`, `user_addresses`, `user_wallets` do Hibernate tự tạo khi `quickbite-user` khởi động.
