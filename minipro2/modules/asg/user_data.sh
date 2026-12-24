
#!/bin/bash

exec > /var/log/user-data.log 2>&1
set -eux

# Apache 및 PHP 설치
dnf install -y httpd php php-mysqli mariadb105

systemctl enable --now httpd

# Aurora DB 정보
DB_HOST="${db_host}"
DB_NAME="${db_name}"
DB_USER="${db_user}"
DB_PASSWORD="${db_password}"

# DB 연결 테스트 페이지 생성
cat > /var/www/html/index.php <<EOF
<?php
\$host = "${db_host}";
\$dbname = "${db_name}";
\$username = "${db_user}";
\$password = "${db_password}";

try {
    \$pdo = new PDO(
        "mysql:host=\$host;dbname=\$dbname;charset=utf8mb4",
        \$username,
        \$password
    );

    echo "<h1>MYWEB</h1>";
    echo "<h2>Aurora DB Connected!</h2>";

} catch (PDOException \$e) {
    http_response_code(500);
    echo "DB Connection Failed";
}
?>
EOF

chown apache:apache /var/www/html/index.php

systemctl restart httpd
