FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update
RUN apt -y install make gcc g++ wget cpio unzip rsync bc file libncurses-dev
RUN apt -y install bzip2 patch cpanminus xz-utils tar bison gawk libssl-dev
RUN apt -y install git dosfstools mtools swig debootstrap qemu qemu-user-static

RUN cpan Data::Dumper English ExtUtils::MakeMaker Thread::Queue FindBin IPC::Cmd

RUN mkdir -p build/buildroot build/atb_tree build/output
