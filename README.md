# atb-buildroot

## Рекомендуемая операционная система

Рекомендуется использовать системы на базе Debian. Например:
* Debian
* Ubuntu
* Linux Mint

В теории подойдет любая Linux система с установленными git, make и Docker.

## Установка зависимостей в Ubuntu 22.04

### Docker
```bash
wget -O get-docker.sh https://get.docker.com
sudo sh get-docker.sh
sudo usermod -aG docker ${USER}
newgrp docker
```

### git и make
```bash
sudo apt update
sudo apt -y install git make
```

## Сборка
* Для сборки необходимо стабильное интернет соединение!

### Последовательность действий

1. Скачать репозиторий
```bash
git clone https://github.com/atb-e/atb-buildroot.git
```

2. Перейти в появившуюся директорию
```bash
cd atb-buildroot
```

3. Выполнить команду make
```bash
make
```

Отобразится список команд:
```
basic commands:
    make atb_rk3568_mpc_r2_linux_6_1_92
    make atb_rk3568_smc_r2_linux_6_1_92

auxiliary commands:
    make docker_drop_build_cache
```

4. Из списка "basic commands" необходимо выбрать соответствующую версию платы  
Например для устройства "ATB-RK3568X-MPC-D" необходимо выбрать команду "make atb_rk3568_mpc_r2_linux_6_1_92" и ввести эту команду в терминал:
```bash
make atb_rk3568_mpc_r2_linux_6_1_92
```
После данной команды будет сформирован и запущен Docker-контейнер.
