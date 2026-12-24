#!/bin/bash

dnf install -y install httpd
echo "My ASG + LB" > /var/www/html/index.html
systemctl start httpd
