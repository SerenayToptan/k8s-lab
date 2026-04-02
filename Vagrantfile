IMAGE_NAME = "bento/ubuntu-20.04"

Vagrant.configure("2") do |config|
  config.ssh.insert_key = false

  config.vm.provider "virtualbox" do |v|
    v.memory = 2048
    v.cpus = 2
  end

  config.vm.define "serenay-master" do |master|
    master.vm.box = IMAGE_NAME
    master.vm.network "private_network", ip: "192.168.50.10"
    master.vm.hostname = "serenay-master"
    master.vm.provision "shell", path: "scripts/master.sh"
  end

  config.vm.define "serenay-worker" do |worker|
    worker.vm.box = IMAGE_NAME
    worker.vm.network "private_network", ip: "192.168.50.11"
    worker.vm.hostname = "serenay-worker"
    worker.vm.provision "shell", path: "scripts/worker.sh"
  end
end
