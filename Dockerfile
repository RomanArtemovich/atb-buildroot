FROM debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update
RUN apt -y install make gcc libncurses-dev

RUN mkdir -p build/buildroot build/atb_tree build/output
