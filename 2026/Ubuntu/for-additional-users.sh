#!/bin/bash
set  -eu -o pipefail

# 日本語関連
mkdir -p ~/.config/autostart
tee ~/.config/autostart/fcitx5.desktop <<EOF
[Desktop Entry]
Type=Application
Exec=/usr/bin/fcitx5 -r -d
Name[ja_JP]=fcitx5
Name=fcitx5
Terminal=false
StartupNotify=false
EOF

# Docker 関連
dockerd-rootless-setuptool.sh install

systemctl --user restart docker

# vagrant-libvirt プラグインのインストール
vagrant plugin install vagrant-libvirt
mkdir -p $HOME/.vagrant.d
tee $HOME/.vagrant.d/Vagrantfile <<EOF
Vagrant.configure('2') do |config|
  config.ssh.forward_agent = true
  config.vm.synced_folder ".", "/vagrant", type: "nfs", nfs_version: "4", nfs_udp: false
end
EOF

sudo usermod -aG libvirt,kvm $USER

echo "再起動します..."
sleep 3
sudo reboot
