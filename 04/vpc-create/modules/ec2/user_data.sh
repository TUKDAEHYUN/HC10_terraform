#!/bin/bash

dnf install -y httpd
echo "MYWEB" > /var/www/html/index.html
systemctl enable --now httpd && systemctl restart httpd
