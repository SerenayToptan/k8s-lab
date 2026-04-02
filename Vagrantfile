IMAGE_NAME = "bento/ubuntu-20.04"

Vagrant.configure("2") do |config|
  config.ssh.insert_key = false

  config.vm.provider "virtualbox" do |v|
    v.memory = 2048
    v.cpus = 2
    # Hyper-V ile uyumluluk icin
    v.customize ["modifyvm", :id, "--paravirtprovider", "hyperv"]
    v.customize ["modifyvm", :id, "--nested-hw-virt", "off"]
  end

  config.vm.define "serenay" do |master|
    master.vm.box = IMAGE_NAME
    master.vm.network "private_network", ip: "192.168.50.10"
    master.vm.hostname = "serenay"
    master.vm.provision "shell", path: "scripts/setup.sh"
  end
end
