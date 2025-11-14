FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Instalar SSH, sudo, nginx y curl
RUN apt-get update && \
    apt-get install -y openssh-server sudo nginx curl && \
    mkdir /var/run/sshd

# Crear usuario ansible
RUN useradd -rm -d /home/ansible -s /bin/bash -g root -G sudo -u 1000 ansible && \
    echo "ansible:ansible" | chpasswd

# Config SSH
RUN echo "ansible ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN echo "PermitRootLogin yes" >> /etc/ssh/sshd_config

# Instalar supervisord
RUN apt-get install -y supervisor

# Crear archivo de configuración para supervisord
RUN mkdir -p /etc/supervisor/conf.d
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 22 80

CMD ["/usr/bin/supervisord", "-n"]
