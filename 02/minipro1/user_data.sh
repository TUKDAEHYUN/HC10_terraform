#!/bin/bash

# docker 설정
sudo dnf install -y docker
sudo systemctl enable --now docker

# web 설정
sudo dnf install -y httpd
echo myDevEC2 | sudo tee -a /var/www/html/index.html
sudo systemctl enable --now httpd
