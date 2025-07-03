FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN echo "deb http://mirror.yandex.ru/debian bookworm main contrib non-free non-free-firmware" > /etc/apt/sources.list
RUN apt update
RUN apt -y install make gcc g++ wget cpio unzip rsync bc file libncurses-dev
RUN apt -y install bzip2 patch cpanminus xz-utils tar bison gawk libssl-dev
RUN apt -y install git dosfstools mtools swig uuid-dev libgnutls28-dev
RUN apt -y install python3 python-is-python3
RUN apt -y install ca-certificates

RUN cpan Data::Dumper English ExtUtils::MakeMaker Thread::Queue FindBin IPC::Cmd

RUN mkdir -p build/buildroot build/atb_tree build/output
