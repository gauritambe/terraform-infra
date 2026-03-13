#!/bin/bash
sudo apt-get update -y
sudo apt install nginx git -y

sudo systemctl enable --now nginx

git clone https://github.com/gauritambe/pet-shop-aws-project.git

sudo mv pet-shop-aws-project/* /var/www/html/
