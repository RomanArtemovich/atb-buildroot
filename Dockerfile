FROM debian:bookworm

ARG USERNAME=build_user
ARG UID=1000
ARG GID=1000

ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=xterm-256color

RUN echo "deb http://mirror.yandex.ru/debian bookworm main contrib non-free non-free-firmware" > /etc/apt/sources.list
RUN apt update
RUN apt -y install make gcc g++ wget cpio unzip rsync bc file libncurses-dev
RUN apt -y install bzip2 patch cpanminus xz-utils tar bison gawk libssl-dev
RUN apt -y install git dosfstools mtools swig uuid-dev libgnutls28-dev
RUN apt -y install python3 python-is-python3
RUN apt -y install ca-certificates sudo

RUN cpan Data::Dumper English ExtUtils::MakeMaker Thread::Queue FindBin IPC::Cmd

RUN mkdir -p build/buildroot build/atb_tree build/output

RUN groupadd -g $GID $USERNAME \
 && useradd -m -u $UID -g $GID -s /bin/bash $USERNAME \
 && usermod -aG sudo $USERNAME \
 && echo '%sudo ALL=(ALL:ALL) NOPASSWD:ALL' > /etc/sudoers.d/010-sudo-nopasswd \
 && chmod 0440 /etc/sudoers.d/010-sudo-nopasswd \
 && visudo -cf /etc/sudoers.d/010-sudo-nopasswd

USER $USERNAME
