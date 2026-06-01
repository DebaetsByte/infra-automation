# Lab Report: Configuration Management with Ansible

## Set up the control node

- IP adressen:
  - lo:
    - 127.0.0.1/8
    - ::1/128
  - eth0 (NAT adapter):
    - 10.0.2.15/24
    - fd17:625c:f037:2:c760:2403:ee30:a9b3/64
    - fe80::ec83:12b2:3991:7d1c/64 (lokaal IPv6 adres)
  - eth1 (Host-only adapter):
    - `172.16.128.253`/16
- Linux distro: AlmaLinux release 9.5 (Teal Serval)
- Linux kernel: Linux control 5.14.0-503.23.2.el9_5.x86_64 #1 SMP PREEMPT_DYNAMIC Wed Feb 12 05:52:18 EST 2025 x86_64 x86_64 x86_64 GNU/Linux
- Ansible versie:
  - commando: `ansible --version`
  - versie: ansible [core 2.15.13]
- Vagrant map:
  - commando: `ls /vagrant/`
  - inhoud vagrant map: ansible LICENSE README.md scripts test Vagrantfile vagrant-hosts.yml

## Applying a role to a managed node

Wat is de naam van deze eigenschap waardoor de bewerking na de eerste uitvoering het doelsysteem niet meer wijzigt?  
Idempotentie

VM in nieuwe verwachte staat brengen: `ansible-playbook -i inventory.yml site.yml`

```bash
PLAY RECAP ******************************************************************************************************************************************************************************************************
srv100                     : ok=31   changed=1    unreachable=0    failed=0    skipped=19   rescued=0    ignored=0
```

Na het toevoegen van andere packages die geïnstalleerd moeten worden, ziet servers.yml er zo uit:

```yml
rhbase_repositories:
  - epel-release
rhbase_install_packages:
  - bind-utils
  - tree
  - bash-completion
  - vim-enhanced
  - git
  - nano
  - setroubleshoot-server
  - wget
```

Gebruikersaccount toevoegen aan servers.yml:

```yml
rhbase_users:
  - name: renz
    comment: "Renz De Baets"
    groups:
      - wheel
    password: "$6$.SDZYcv7l1Fmkpzx$Kz.3D78Rfus9cvXBVspsnqlkHmg7v6YqPiTKnCuXnDfJmQTtLFJx8.5CoKkjn4eOfY0WqBBqWQ5dzPu0fur71/"
    ssh_key: "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCliD5snk6oWfi7sEG34eI0+CA3aj2Nx6lEBvbUoaki22gHGsK3doK1QhoMzqs6f+AVEKk21mryyY3cKu23LPLXdh3I4r/FBj2EGJfZH37psDqQqID9Lu2NSsUY+5TBU4xyOyP8DBVg20TUfgCsECiYsbpsZpJO5LjSJUHXYQQzoRaoxREMFNAO/JZ6gcWG3nkyG9XAFlPu870ltHVL19+5/zLYxGEKOO5C1vnRLASJXRDbvKZrcofDb1yufJoU4Y/DJPDkxOBg9nC/6YV1avYEfPj0rGHq1NhZoU8B9kveToQP+/RGAzqsKFu631mZkz5uhDzLLIDEhsnpVUPQEtk8+pBYxBNWOi23YwtkmWjHn8WC9EjpvvrySmlqUJhCXLwwgReMaO5cbAlDOb25413rPtXtT4Q9QR+tK3iCn6uUfOhb3xABGrK46c1Sn3M6JwjZd1dOHBEkyvGMx/6VleDmK1pBN0eN6bzipzbodWyA9DMMyBjnQhBvBO81vdc4bS8= renzd@Book3_van_Renz"
```

Testen ssh op srv100: `ssh renz@172.16.128.100`

## Web applicatie server

```yml
# /host_vars/srv100.yml
---
rhbase_install_packages:
  - bind-utils
  - tree
  - bash-completion
  - vim-enhanced
  - git
  - nano
  - setroubleshoot-server
  - wget
  - mariadb-server
  - httpd
  - php
  - php-mysqlnd
rhbase_start_services:
  - httpd
  - mariadb
rhbase_firewall_allow_services:
  - http
  - https
```

Kunt u de standaardwebpagina openen op `http://172.16.128.100` en `https://172.16.128.100`? Werkt de databaseserver en kunt u een console openen met `sudo mysql`?  
Ik kan surfen naar webpagina via http en https.

```bash
[renz@srv100 ~]$ sudo mysql

We trust you have received the usual lecture from the local System
Administrator. It usually boils down to these three things:

    #1) Respect the privacy of others.
    #2) Think before you type.
    #3) With great power comes great responsibility.

[sudo] password for renz:
Welcome to the MariaDB monitor.  Commands end with ; or \g.
Your MariaDB connection id is 3
Server version: 10.5.27-MariaDB MariaDB Server

Copyright (c) 2000, 2018, Oracle, MariaDB Corporation Ab and others.

Type 'help;' or '\h' for help. Type '\c' to clear the current input statement.

MariaDB [(none)]>
```

## PHP applicatie

```yml
# site.yml
---
- name: Configure srv100 # Naam van taak
  hosts: srv100 # host/groepsnaam
  roles:
    - bertvv.rh-base
  tasks:
    - name: Ansible demo
      ansible.builtin.debug:
        msg: "Hello from host {{ ansible_fqdn }}!"

    - name: Copy database creation script to /tmp
      ansible.builtin.copy:
        src: ./files/db.sql
        dest: /tmp/db.sql
        mode: "0644"

    - name: Copy PHP script to web root
      ansible.builtin.copy:
        src: ./files/test.php
        dest: /var/www/html/index.php
        mode: "0644"

    - name: Create and initialize the database
      community.mysql.mysql_db:
        name: "{{ db_name }}"
        state: import
        target: /tmp/db.sql
        login_unix_socket: /var/lib/mysql/mysql.sock

    - name: Create database user with privileges
      community.mysql.mysql_user:
        name: "{{ db_user }}"
        password: "{{ db_password }}"
        priv: "{{ db_name }}.*:ALL"
        state: present
        login_unix_socket: /var/lib/mysql/mysql.sock
```

In srv100.yml moeten de variabelen gedeclareerd worden en python sql extensie:

```yml
# /host_vars/srv100.yml
---
rhbase_install_packages:
  - bind-utils
  - tree
  - bash-completion
  - vim-enhanced
  - git
  - nano
  - setroubleshoot-server
  - wget
  - mariadb-server
  - httpd
  - php
  - php-mysqlnd
  - mod_ssl
  - python3-PyMySQL # python sql extensie
rhbase_start_services:
  - httpd
  - mariadb
rhbase_firewall_allow_services:
  - http
  - https
rhbase_selinux_booleans:
  - httpd_can_network_connect

# variabelen voor databank
db_name: appdb
db_user: appuser
db_password: "let me in"
```

**Test** de databank:

```bash
# VM control
cd /vagrant/ansible
ansible-playbook -i inventory.yml site.yml

# VM srv100
sudo mysql

MariaDB [(none)]> show databases;
+--------------------+
| Database           |
+--------------------+
| appdb              |
| information_schema |
| mysql              |
| performance_schema |
+--------------------+
4 rows in set (0.002 sec)
```

Surf naar `https://172.16.128.100/`, je zou het volgende moeten zien: ![Website test DB](img\report2-img\website-demo-test-db.png)

## SSL certificaat

Rol bertvv.httpd installeren `ansible-galaxy install bertvv.httpd` en plaats deze in requirements.yml:

```yml
# requirements.yml
---
roles:
  - name: bertvv.rh-base
  - name: bertvv.httpd

# in srv100.yml
httpd_ssl:
  - certificate_file: files/ssl/mysite.crt
    certificate_key_file: files/ssl/mysite.key
```

Uitvoeren op control:

```bash
mkdir -p ansible/files/ssl
cd ansible/files/ssl

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout mysite.key \
  -out mysite.crt \
  -subj "/C=BE/ST=Oost-Vlaanderen/L=Gent/O=HOGENT/OU=TI/CN=172.16.128.100"
```

Controleren of de keys gegenereerd zijn (op srv100):

```bash
sudo ls -l /etc/pki/tls/certs/
sudo ls -l /etc/pki/tls/private/
sudo systemctl restart httpd
```

Op control kun je https testen door curl -k:

```bash
curl -k https://172.16.128.100
```

## Idempotentie databank

Handler instellen:

```yml
    - name: Copy database creation script to /tmp
      ansible.builtin.copy:
        src: ./files/db.sql
        dest: /tmp/db.sql
        mode: "0644"
      notify: Create and initialize the database
      # Andere taken...
  handlers:
    - name: Create and initialize the database
      community.mysql.mysql_db:
        name: "{{ db_name }}"
        state: import
        target: /tmp/db.sql
        login_unix_socket: /var/lib/mysql/mysql.sock
```

## DNS

Aanpassingen aan de bestanden:

vagrant-hosts.yml

```yaml
- name: srv001
  ip: 172.16.128.1
  netmask: 255.255.0.0
```

inventory.yml

```yaml
srv001:
  ansible_host: 172.16.128.1
  ansible_ssh_private_key_file: ~/.ssh/srv001_key
```

Voordat dit werkt moet er eerst nog de ssh key van virtualbox map gekopieerd worden naar map waar Ansible aan kan, in control.sh:

```bash
cp /vagrant/.vagrant/machines/srv001/virtualbox/private_key ${SSH_DIR}/srv001_key
chmod 600 ${SSH_DIR}/srv001_key
```

requirements.yml

```yaml
# requirements.yml
---
roles:
  - name: bertvv.rh-base
  - name: bertvv.httpd
  - name: bertvv.bind # Toegevoegde lijn -> Ansible rol bind installeren
```

site.yml

```yaml
# ...
- name: Configure srv001
  hosts: srv001
  roles:
    - bertvv.rh-base
    - bertvv.bind
```

### Caching name server

srv001.yml

```yaml
# /host_vars/srv001.yml
---
bind_allow_query:
  - any
bind_allow_recursion:
  - any
bind_forward_only:
  - true
bind_forwarders: # Upstream DNS-servers (voor caching/forwarding).
  - 8.8.8.8 # Google
  - 1.1.1.1 # Cloudlfare
  - 193.190.173.1 # HOGENT DNS
  - 193.190.173.2 # HOGENT DNS
bind_dnssec_enable: false
bind_listen_ipv4:
  - any
```

Indien de service runt, check de configuratie op srv001:

```bash
# serivce check
[vagrant@srv001 ~]$ sudo systemctl status named
● named.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/named.service; enabled; preset: disabled)
     Active: active (running) since Wed 2025-10-29 11:13:15 UTC; 1h 53min ago
    Process: 11420 ExecStartPre=/bin/bash -c if [ ! "$DISABLE_ZONE_CHECKING" == "yes" ]; then /usr/sbin/named-checkconf -z "$NAMEDCONF"; else echo "Checking of zone files is disabled"; fi (code=exited, status>
    Process: 11422 ExecStart=/usr/sbin/named -u named -c ${NAMEDCONF} $OPTIONS (code=exited, status=0/SUCCESS)
    Process: 25793 ExecReload=/bin/sh -c if /usr/sbin/rndc null > /dev/null 2>&1; then /usr/sbin/rndc reload; else /bin/kill -HUP $MAINPID; fi (code=exited, status=0/SUCCESS)
   Main PID: 11423 (named)
      Tasks: 10 (limit: 18768)
     Memory: 30.7M
        CPU: 810ms
     CGroup: /system.slice/named.service
             └─11423 /usr/sbin/named -u named -c /etc/named.conf

Oct 29 13:03:25 srv001 named[11423]: sizing zone task pool based on 5 zones
Oct 29 13:03:25 srv001 named[11423]: configuring command channel from '/etc/rndc.key'
Oct 29 13:03:25 srv001 named[11423]: configuring command channel from '/etc/rndc.key'
Oct 29 13:03:25 srv001 named[11423]: reloading configuration succeeded
Oct 29 13:03:25 srv001 named[11423]: reloading zones succeeded
Oct 29 13:03:25 srv001 named[11423]: all zones loaded
Oct 29 13:03:25 srv001 named[11423]: running
Oct 29 13:03:25 srv001 sh[25798]: server reload successful
Oct 29 13:03:25 srv001 systemd[1]: Reloaded Berkeley Internet Name Domain (DNS).
Oct 29 13:03:27 srv001 named[11423]: managed-keys-zone: DNSKEY set for zone '.' could not be verified with current keys
# open poorten / poorten waarop systeem luistert
[vagrant@srv001 ~]$ sudo ss -tulnp | grep :53
udp   UNCONN 0      0          127.0.0.1:53        0.0.0.0:*    users:(("named",pid=11423,fd=33))
udp   UNCONN 0      0          127.0.0.1:53        0.0.0.0:*    users:(("named",pid=11423,fd=32))
udp   UNCONN 0      0              [::1]:53           [::]:*    users:(("named",pid=11423,fd=38))
udp   UNCONN 0      0              [::1]:53           [::]:*    users:(("named",pid=11423,fd=39))
tcp   LISTEN 0      10         127.0.0.1:53        0.0.0.0:*    users:(("named",pid=11423,fd=36))
tcp   LISTEN 0      10         127.0.0.1:53        0.0.0.0:*    users:(("named",pid=11423,fd=34))
tcp   LISTEN 0      10             [::1]:53           [::]:*    users:(("named",pid=11423,fd=41))
tcp   LISTEN 0      10             [::1]:53           [::]:*    users:(("named",pid=11423,fd=40))
# service logs
[vagrant@srv001 ~]$ sudo journalctl -u named -f
Oct 29 13:03:25 srv001 named[11423]: sizing zone task pool based on 5 zones
Oct 29 13:03:25 srv001 named[11423]: configuring command channel from '/etc/rndc.key'
Oct 29 13:03:25 srv001 named[11423]: configuring command channel from '/etc/rndc.key'
Oct 29 13:03:25 srv001 named[11423]: reloading configuration succeeded
Oct 29 13:03:25 srv001 named[11423]: reloading zones succeeded
Oct 29 13:03:25 srv001 named[11423]: all zones loaded
Oct 29 13:03:25 srv001 named[11423]: running
Oct 29 13:03:25 srv001 sh[25798]: server reload successful
Oct 29 13:03:25 srv001 systemd[1]: Reloaded Berkeley Internet Name Domain (DNS).
Oct 29 13:03:27 srv001 named[11423]: managed-keys-zone: DNSKEY set for zone '.' could not be verified with current keys
# main configuration file
vagrant@srv001 ~]$ sudo cat /etc/named.conf
//
// named.conf
//
//
// Ansible managed
//
//
options {
  listen-on port 53 { 127.0.0.1; };
  listen-on-v6 port 53 { ::1; };
  directory   "/var/named";
  dump-file   "/var/named/data/cache_dump.db";
  statistics-file "/var/named/data/named_stats.txt";
  memstatistics-file "/var/named/data/named_mem_stats.txt";
  allow-query     { any; };

  recursion no;
  forwarders { 8.8.8.8; 1.1.1.1; 193.190.173.1; 193.190.173.2; };  forward only;
  rrset-order { order random; };

  dnssec-validation True;

  /* Path to ISC DLV key */
  bindkeys-file "/etc/named.iscdlv.key";

  managed-keys-directory "/var/named/dynamic";

  pid-file "/run/named/named.pid";
  session-keyfile "/run/named/session.key";
};


logging {
  channel default_debug {
    file "data/named.run";
    severity dynamic;
    print-time yes;
  };
};

include "/etc/named.root.key";
include "/etc/named.rfc1912.zones";
# query log inschakelen
[vagrant@srv001 ~]$ sudo rndc querylog on
# query naar DNS service
[vagrant@srv001 ~]$ dig @127.0.0.1 infra.lan

; <<>> DiG 9.16.23-RH <<>> @127.0.0.1 infra.lan
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: REFUSED, id: 60628
;; flags: qr rd; QUERY: 1, ANSWER: 0, AUTHORITY: 0, ADDITIONAL: 1
;; WARNING: recursion requested but not available

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
; COOKIE: 4e5ef4138f8a6436010000006902125bb2cb433f375e033f (good)
;; QUESTION SECTION:
;infra.lan.                     IN      A

;; Query time: 0 msec
;; SERVER: 127.0.0.1#53(127.0.0.1)
;; WHEN: Wed Oct 29 13:10:51 UTC 2025
;; MSG SIZE  rcvd: 66
```

Stel firewall in zodat dns toegestaan wordt.

```bash
sudo firewall-cmd --add-service=dns --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
```

Voor het volgende commando moet je op control VM de DNS-server toevoegen aan het resolv.conf bestand.

```bash
sudo nano /etc/resolv.conf
# in het bestand voeg je het volgende toe:
nameserver 172.16.128.1
# Ctrl+X -> opslaan en exit
# Test DNS server - query vanaf control naar DNS
[vagrant@control ansible]$ dig @172.16.128.1 google.be

; <<>> DiG 9.16.23-RH <<>> @172.16.128.1 google.be
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: REFUSED, id: 30781
;; flags: qr rd; QUERY: 1, ANSWER: 0, AUTHORITY: 0, ADDITIONAL: 1
;; WARNING: recursion requested but not available

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
; COOKIE: ade88051a429ba390100000069025cdd66fc2e94338bcbec (good)
;; QUESTION SECTION:
;google.be.                     IN      A

;; Query time: 4 msec
;; SERVER: 172.16.128.1#53(172.16.128.1)
;; WHEN: Wed Oct 29 18:28:45 UTC 2025
;; MSG SIZE  rcvd: 66
```

Check de logs opnieuw, kan je zien welke queries verzonden zijn en welke response de server gaf?  
Ja, deze komen onderaan de logs erbij:

```bash
[vagrant@srv001 ~]$ sudo journalctl -u named -f
Oct 29 16:04:41 srv001 named[818]: configuring command channel from '/etc/rndc.key'
Oct 29 16:04:41 srv001 named[818]: reloading configuration succeeded
Oct 29 16:04:41 srv001 named[818]: reloading zones succeeded
Oct 29 16:04:41 srv001 named[818]: all zones loaded
Oct 29 16:04:41 srv001 named[818]: running
Oct 29 16:04:41 srv001 sh[12808]: server reload successful
Oct 29 16:04:41 srv001 systemd[1]: Reloaded Berkeley Internet Name Domain (DNS).
Oct 29 16:04:43 srv001 named[818]: managed-keys-zone: DNSKEY set for zone '.' could not be verified with current keys
Oct 29 19:49:01 srv001 named[818]: received control channel command 'querylog on'
Oct 29 19:49:01 srv001 named[818]: query logging is now on
Oct 29 19:49:12 srv001 named[818]: client @0x7f2e080028c8 172.16.128.253#35027 (google.be): query: google.be IN A +E(0)K (172.16.128.1)
Oct 29 19:49:12 srv001 named[818]: client @0x7f2e080028c8 172.16.128.253#35027 (google.be): query failed (REFUSED) for google.be/IN/A at ../../../lib/ns/query.c:5510
```

### Authoritative name server

srv001.yml

```yaml
# ...
# Authoritative name server
bind_zones:
  - name: infra.lan
    networks:
      - 172.16.128.0/24
    primaries:
      - 172.16.128.1
    hosts:
      - name: srv001
        ip: 172.16.128.1
      - name: www
        ip: 172.16.128.1
        aliases:
          - infra.lan
```

Checks uitvoeren:

```bash
vagrant@srv001 ~]$ sudo cat /etc/named.conf
//
// named.conf
//
//
// Ansible managed
//
//
options {
  listen-on port 53 { any; };
  listen-on-v6 port 53 { ::1; };
  directory   "/var/named";
  dump-file   "/var/named/data/cache_dump.db";
  statistics-file "/var/named/data/named_stats.txt";
  memstatistics-file "/var/named/data/named_mem_stats.txt";
  allow-query     { any; };

  recursion no;
  forwarders { 8.8.8.8; 1.1.1.1; 193.190.173.1; 193.190.173.2; };  forward only;
  rrset-order { order random; };

  dnssec-validation True;

  /* Path to ISC DLV key */
  bindkeys-file "/etc/named.iscdlv.key";

  managed-keys-directory "/var/named/dynamic";

  pid-file "/run/named/named.pid";
  session-keyfile "/run/named/session.key";
};


logging {
  channel default_debug {
    file "data/named.run";
    severity dynamic;
    print-time yes;
  };
};

include "/etc/named.root.key";
include "/etc/named.rfc1912.zones";
```

```bash
# control node zone transfer proberen
[vagrant@control ansible]$ dig @172.16.128.1 infra.lan AXFR

; <<>> DiG 9.16.23-RH <<>> @172.16.128.1 infra.lan AXFR
; (1 server found)
;; global options: +cmd
; Transfer failed.
```

```bash
# srv001 logs bekijken
[vagrant@srv001 ~]$ sudo journalctl -u named -f
Oct 29 16:04:41 srv001 named[818]: running
Oct 29 16:04:41 srv001 sh[12808]: server reload successful
Oct 29 16:04:41 srv001 systemd[1]: Reloaded Berkeley Internet Name Domain (DNS).
Oct 29 16:04:43 srv001 named[818]: managed-keys-zone: DNSKEY set for zone '.' could not be verified with current keys
Oct 29 19:49:01 srv001 named[818]: received control channel command 'querylog on'
Oct 29 19:49:01 srv001 named[818]: query logging is now on
Oct 29 19:49:12 srv001 named[818]: client @0x7f2e080028c8 172.16.128.253#35027 (google.be): query: google.be IN A +E(0)K (172.16.128.1)
Oct 29 19:49:12 srv001 named[818]: client @0x7f2e080028c8 172.16.128.253#35027 (google.be): query failed (REFUSED) for google.be/IN/A at ../../../lib/ns/query.c:5510
Oct 29 19:50:44 srv001 named[818]: client @0x7f2e080028c8 172.16.128.1#46031 (infra.lan): query: infra.lan IN A +E(0)K (172.16.128.1)
Oct 29 19:50:44 srv001 named[818]: client @0x7f2e080028c8 172.16.128.1#46031 (infra.lan): query failed (REFUSED) for infra.lan/IN/A at ../../../lib/ns/query.c:5510
Oct 29 19:52:01 srv001 named[818]: client @0x7f2e080d17c8 172.16.128.253#35423 (infra.lan): query: infra.lan IN AXFR -E(0)TK (172.16.128.1)
Oct 29 19:52:01 srv001 named[818]: client @0x7f2e080d17c8 172.16.128.253#35423 (infra.lan): bad zone transfer request: 'infra.lan/IN': non-authoritative zone (NOTAUTH)
```

### Secondary name server

In vagrant-hosts.yml:

```yaml
- name: srv002
  ip: 172.16.128.2
  netmask: 255.255.0.0
```

inventory.yml

```yaml
srv002:
  ansible_host: 172.16.128.2
  ansible_ssh_private_key_file: ~/.ssh/srv002_key
```

Voordat dit werkt moet er eerst nog de ssh key van virtualbox map gekopieerd worden naar map waar Ansible aan kan, in control.sh:

```bash
cp /vagrant/.vagrant/machines/srv002/virtualbox/private_key ${SSH_DIR}/srv002_key
chmod 600 ${SSH_DIR}/srv002_key
```

site.yml: kopieer blokje van srv001 en pas naamgeving aan.

```yaml
- name: Configure srv002
  hosts: srv002
  roles:
    - bertvv.rh-base
    - bertvv.bind
```

srv002.yml

```yaml
# /host_vars/srv002.yml
---
# firewall
rhbase_firewall_allow_services:
  - dns

# dns server config
bind_allow_query:
  - any
bind_allow_recursion:
  - false
bind_dnssec_enable: false
bind_listen_ipv4:
  - any

bind_zones:
  - name: infra.lan
    type: secondary
    primaries:
      - 172.16.128.1
```

Controles wanneer service runt:

```bash
# server logs
[vagrant@srv002 ~]$ sudo journalctl -u named -f
Nov 05 10:17:46 srv002 named[29392]: configuring command channel from '/etc/rndc.key'
Nov 05 10:17:46 srv002 named[29392]: configuring command channel from '/etc/rndc.key'
Nov 05 10:17:46 srv002 named[29392]: reloading configuration succeeded
Nov 05 10:17:46 srv002 named[29392]: resolver priming query complete
Nov 05 10:17:46 srv002 named[29392]: reloading zones succeeded
Nov 05 10:17:46 srv002 named[29392]: managed-keys-zone: Unable to fetch DNSKEY set '.': operation canceled
Nov 05 10:17:46 srv002 named[29392]: all zones loaded
Nov 05 10:17:46 srv002 named[29392]: running
Nov 05 10:17:46 srv002 sh[29520]: server reload successful
Nov 05 10:17:46 srv002 systemd[1]: Reloaded Berkeley Internet Name Domain (DNS).
# query log inschakelen
[vagrant@srv002 ~]$ sudo rndc querylog on
```

```bash
[vagrant@control ansible]$ dig @172.16.128.2 infra.lan

; <<>> DiG 9.16.23-RH <<>> @172.16.128.2 infra.lan
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 51780
;; flags: qr aa rd; QUERY: 1, ANSWER: 0, AUTHORITY: 1, ADDITIONAL: 1
;; WARNING: recursion requested but not available

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
; COOKIE: 1ac873bcbcde23d501000000690b2c5e99dc38b5f003664f (good)
;; QUESTION SECTION:
;infra.lan.                     IN      A

;; AUTHORITY SECTION:
infra.lan.              86400   IN      SOA     srv001.infra.lan. hostmaster.infra.lan. 1761766560 86400 3600 604800 86400

;; Query time: 4 msec
;; SERVER: 172.16.128.2#53(172.16.128.2)
;; WHEN: Wed Nov 05 10:52:15 UTC 2025
;; MSG SIZE  rcvd: 120
```

srv101 toevoegen aan dns bestand op primaire dns server:
`sudo nano /var/named/infra.lan.zone` -> `srv101   IN A   172.16.128.101`

```bash
[vagrant@control ansible]$ dig @172.16.128.2 srv101.infra.lan

; <<>> DiG 9.16.23-RH <<>> @172.16.128.2 srv101.infra.lan
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 37088
;; flags: qr aa rd; QUERY: 1, ANSWER: 0, AUTHORITY: 1, ADDITIONAL: 1
;; WARNING: recursion requested but not available

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
; COOKIE: b6db437be4e5c06401000000690b2d472894e46efb1d19f3 (good)
;; QUESTION SECTION:
;srv101.infra.lan.              IN      A

;; AUTHORITY SECTION:
infra.lan.              86400   IN      SOA     srv001.infra.lan. hostmaster.infra.lan. 1761766560 86400 3600 604800 86400

;; Query time: 1 msec
;; SERVER: 172.16.128.2#53(172.16.128.2)
;; WHEN: Wed Nov 05 10:56:07 UTC 2025
;; MSG SIZE  rcvd: 127
```

## DHCP

Nieuwe rol installeren:

```yaml
# requirements.yml
---
roles:
  - name: bertvv.rh-base
  - name: bertvv.httpd
  - name: bertvv.bind
  - name: bertvv.dhcp
```

vagrant-hosts.yml toevoegen srv003

```yaml
- name: srv003
  ip: 172.16.128.3
  netmask: 255.255.0.0
```

```yaml
srv003:
  ansible_host: 172.16.128.3
  ansible_ssh_private_key_file: ~/.ssh/srv003_key
```

Voordat dit werkt moet er eerst nog de ssh key van virtualbox map gekopieerd worden naar map waar Ansible aan kan, in control.sh:

```bash
cp /vagrant/.vagrant/machines/srv003/virtualbox/private_key ~/.ssh/srv003_key
chmod 600 ~/.ssh/srv003_key
```

site.yml

```yaml
- name: Configure srv003
  hosts: srv003
  roles:
    - bertvv.rh-base
    - bertvv.dhcp
```

Maak bestand srv003.yml in host_vars:

```yaml
# /host_vars/srv003.yml
---
# firewall
rhbase_firewall_allow_services:
  - dhcp

# DHCP
dhcp_global_domain_name: infra.lan
dhcp_global_dns_servers:
  - 172.16.128.1 # Primary DNS
  - 172.16.128.2 # Secondary DNS

dhcp_default_lease_time: 14400 # 4h
dhcp_max_lease_time: 14400

dhcp_subnets:
  # # Subnet waar DHCP server zelf in zit (empty)
  # - ip: 172.16.128.0
  #   netmask: 255.255.128.0

  # Subnet waar guest leases komen
  - ip: 172.16.0.0
    netmask: 255.255.128.0 # /17
    range_begin: 172.16.0.2
    range_end: 172.16.127.254
    routers: 172.16.255.254 # Router r001
    domain_name_servers:
      - 172.16.128.1
      - 172.16.128.2
    domain_name: infra.lan

# Workstations (reserved IP): 172.16.192.1 - 172.16.255.253
# Reserved host (ws0001)
dhcp_hosts:
  - name: ws0001
    mac: "08:00:27:b8:99:c2"
    ip: 172.16.192.10
    routers:
      - 172.16.255.254
    domain_name_servers:
      - 172.16.128.1
      - 172.16.128.2
    domain_name: infra.lan
```

Nieuwe rollen installeren: `ansible-galaxy install -r requirements.yml` en daarna ansible uitvoeren voor srv003: `ansible-playbook -i inventory.yml --limit srv003 site.yml`.

## Router VyOS

Eerst installeren van Vagrant plugin vyos: `vagrant plugin install vagrant-vyos`.

Daarna pas Vagrantfile aan:

```ruby
      # Allow setting a custom SSH username and password
      node.ssh.username = host['ssh_username'] if host.key? 'ssh_username'
      node.ssh.password = host['ssh_password'] if host.key? 'ssh_password'
```

en voeg in vagrant-hosts.yml toe:

```yaml
- name: r001
  ip: 172.16.255.254
  netmask: 255.255.0.0
  box: vyos/current
  ssh_username: vyos
  ssh_password: vyos
```

Controleer de netwerkinstellingen:

```bash
vyos@r001:~$ show interfaces
Codes: S - State, L - Link, u - Up, D - Down, A - Admin Down
Interface    IP Address         MAC                VRF        MTU  S/L    Description
-----------  -----------------  -----------------  -------  -----  -----  -------------
eth0         10.0.2.15/24       08:00:27:8d:c0:4d  default   1500  u/u
eth1         172.16.255.254/16  08:00:27:c4:56:58  default   1500  u/u
lo           127.0.0.1/8        00:00:00:00:00:00  default  65536  u/u
             ::1/128
```

### 2.7.3 Managing the router with Ansible

Toevoegen aan inventory.yml:

```yaml
routers:
  hosts:
    r001:
      ansible_host: 172.16.255.254
      ansible_user: vyos
      ansible_ssh_pass: vyos
      ansible_network_os: vyos
      ansible_connection: network_cli
      # fix ssh
      ansible_ssh_extra_args: "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
```

Voordat dit werkt moet er eerst nog de ssh key van virtualbox map gekopieerd worden naar map waar Ansible aan kan:

```bash
cp /vagrant/.vagrant/machines/r001/virtualbox/private_key ${SSH_DIR}/r001_key
chmod 600 ${SSH_DIR}/r001_key
```

Check VM bereikbaar met ansible: `ansible -i inventory.yml r001 -m ping` en controleer of het mogelijk is om vyos_facts van de machine `ansible -i inventory.yml r001 -m vyos_facts`.  
Het laatste commando faalt, omdat de module Paramiko niet geïnstalleerd is:

```bash
[vagrant@control ansible]$ ansible -i inventory.yml r001 -m vyos_facts
[WARNING]: ansible-pylibssh not installed, falling back to paramiko
r001 | FAILED! => {
    "changed": false,
    "msg": "paramiko is not installed: No module named 'paramiko'"
}
```

Voer handmatig `ssh vyos@172.16.255.254` uit om de fingerprint op te slaan. Voer opnieuw `ansible -i inventory.yml r001 -m vyos_facts` uit, nu zou de router moeten antwoorden.

Vul requirements.yml aan:

```yaml
# ...
collections:
  - name: vyos.vyos
```

router-config.yml

```yml
# router-config.yml
---
- name: Configure r001
  hosts: r001
  gather_facts: false
  become: false # VyOS gebruikt zijn eigen privilege model
  collections:
    - vyos.vyos

  pre_tasks:
    - name: Ensure Python pip packages for SSH backends are installed on control node
      delegate_to: localhost
      become: false
      ansible.builtin.pip:
        name:
          - paramiko
          - ansible-pylibssh
        state: present

  tasks:
    - name: Set IP address on internal interface (LAN)
      vyos_config:
        lines:
          - set interfaces ethernet eth1 address '172.16.255.254/16'
          - set interfaces ethernet eth1 description 'LAN'
        save: true
    - name: Set DHCP and description for WAN interface
      vyos_config:
        lines:
          - set interfaces ethernet eth0 address dhcp
          - set interfaces ethernet eth0 description 'WAN'
        save: true
    - name: Set router hostname
      vyos_config:
        lines:
          - set system host-name 'r001'
        save: true
    - name: set static route to internet
      vyos_config:
        lines:
          - set protocols static route 0.0.0.0/0 next-hop 10.0.2.2
    - name: Enable NAT for outbound traffic from LAN
      vyos_config:
        lines:
          - set nat source rule 100 description 'NAT from LAN to WAN'
          - set nat source rule 100 outbound-interface name 'eth0'
          - set nat source rule 100 source address '172.16.0.0/16'
          - set nat source rule 100 translation address 'masquerade'
        save: true

    # Optioneel: port forwarding HTTP/HTTPS
    - name: Set a port forwarding rule for HTTP
      vyos_config:
        lines:
          - set nat destination rule 100 destination port '80'
          - set nat destination rule 100 inbound-interface name 'eth0'
          - set nat destination rule 100 protocol 'tcp'
          - set nat destination rule 100 translation address '172.16.128.100'
          - set nat destination rule 100 translation port '80'
        save: true
    - name: Set a port forwarding rule for HTTPS
      vyos_config:
        lines:
          - set nat destination rule 101 destination port '443'
          - set nat destination rule 101 inbound-interface name 'eth0'
          - set nat destination rule 101 protocol 'tcp'
          - set nat destination rule 101 translation address '172.16.128.100'
          - set nat destination rule 101 translation port '443'
        save: true

    # Voor zekerheid nog eens opslaan, moest ik ergens save vergeten zijn bij bovenstaande config
    - name: Save config for after reboot
      vyos_config:
        save: true
```

## A working LAN

Kali Linux machine installeren en toevoegen aan het netwerk. Ik heb moeten troubleshooten voor de DNS te laten werken.

## Automatisatie voor Ansible bij vagrant up

control.sh:

```bash
#! /bin/bash
#
# Provisioning script for Ansible control node

#--------- Bash settings ------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't mask errors in piped commands

#--------- Variables ----------------------------------------------------------

# Location of provisioning scripts and files
export readonly PROVISIONING_SCRIPTS="/vagrant/scripts/"
# Location of files to be copied to this server
export readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/${HOSTNAME}"

#---------- Load utility functions --------------------------------------------
#list of VM names and their IP addresses
readonly SSH_DIR="/home/vagrant/.ssh"
readonly KEY_DIR="${SSH_DIR}/keys"
declare -A VM_IPS=(
  ["control"]="172.16.128.253"
  ["srv001"]="172.16.128.1"
  ["srv002"]="172.16.128.2"
  ["srv003"]="172.16.128.3"
  ["srv004"]="172.16.128.4"
  ["srv100"]="172.16.128.100"
  ["r001"]="172.16.255.254"
)
source ${PROVISIONING_SCRIPTS}/util.sh

#---------- Provision host ----------------------------------------------------

log "Starting server specific provisioning tasks on host ${HOSTNAME}"

log "Installing Ansible and dependencies"

dnf install --assumeyes \
  epel-release

dnf install --assumeyes \
  bash-completion \
  bats \
  bind-utils \
  mc \
  psmisc \
  python3-libselinux \
  python3-libsemanage \
  python3-netaddr \
  python3-pip \
  python3-PyMySQL \
  sshpass \
  tree \
  vim-enhanced

if [ ! -d "${KEY_DIR}" ]; then
  log "Creating directory for SSH keys"
  mkdir --parents "${KEY_DIR}"
  chmod 700 "${KEY_DIR}"
fi

chown -R vagrant:vagrant ${SSH_DIR}
chmod 700 "${SSH_DIR}"

for vm_name in "${!VM_IPS[@]}"; do
  vm_key_path="/vagrant/.vagrant/machines/${vm_name}/virtualbox/private_key"
  if [ -f "${vm_key_path}" ]; then
    log "Copying SSH key for ${vm_name}"
    cp "${vm_key_path}" "${KEY_DIR}/${vm_name}_key"
    chmod 600 "${KEY_DIR}/${vm_name}_key"
    chown -R vagrant:vagrant "${KEY_DIR}/${vm_name}_key"
    log "Added SSH key for ${vm_name}"
  else
    log "No SSH key found for ${vm_name}"
  fi
done

for ip in "${!VM_IPS[@]}"; do
  if ping -c 1 -W 1 "${VM_IPS[$ip]}" &> /dev/null; then
    log "Adding known hosts entry for ${ip}"
    ssh-keyscan -H "${VM_IPS[$ip]}" >> "${SSH_DIR}/known_hosts"
  else
    log "Could not add known hosts entry for ${ip}"
  fi
done

sudo --login --non-interactive --user=vagrant -- \
  pip install ansible

# loop hierboven...
# private key voor ssh kopiëren voor juiste permissies in te stellen
# cp /vagrant/.vagrant/machines/srv100/virtualbox/private_key ${KEY_DIR}/srv100_key
# chmod 600 ${KEY_DIR}/srv100_key

# cp /vagrant/.vagrant/machines/srv001/virtualbox/private_key ${KEY_DIR}/srv001_key
# chmod 600 ${KEY_DIR}/srv001_key

# cp /vagrant/.vagrant/machines/srv002/virtualbox/private_key ${KEY_DIR}/srv002_key
# chmod 600 ${KEY_DIR}/srv002_key

# cp /vagrant/.vagrant/machines/srv003/virtualbox/private_key ${KEY_DIR}/srv003_key
# chmod 600 ${KEY_DIR}/srv003_key

# cp /vagrant/.vagrant/machines/r001/virtualbox/private_key ${KEY_DIR}/r001_key
# chmod 600 ${KEY_DIR}/r001_key

# Rollen installeren
sudo --login --non-interactive --user=vagrant -- \
  ansible-galaxy install -r /vagrant/ansible/requirements.yml

# Ansible uitrollen
# servers
sudo --login --non-interactive --user=vagrant -- \
  ansible-playbook -i /vagrant/ansible/inventory.yml /vagrant/ansible/site.yml

# router
sudo --login --non-interactive --user=vagrant -- \
  ansible-playbook -i /vagrant/ansible/inventory.yml /vagrant/ansible/router-config.yml
```

## Oplossing voor DNS probleem

In `srv001.yml` moest dit nog staan onder "bind_zones":

```yaml
networks:
  - "172.16"
```

## Resources

- <https://galaxy.ansible.com/ui/standalone/roles/bertvv/rh-base/documentation/>
- <https://docs.ansible.com/ansible/latest/collections/index_module.html>
- <https://galaxy.ansible.com/ui/standalone/roles/bertvv/httpd/>
- <https://docs.ansible.com/projects/ansible/latest/collections/vyos/vyos/index.html>

Voor router Vyos vooral zelf moeten opzoeken, want ChatGPT gaf foute config lines.

### Reflectie AI

Ik heb AI gebruikt voor basis opstelling van een Ansible script of voor stappenplan hoe ik best aan iets kan beginnen. Daarna bekijk je natuurlijk het antwoord of dit wel logisch is en controleer of dat ook juist is. Voor sommige zaken moet je kan je niet anders dan zelf zaken opzoeken, omdat Aritificiële Intelligentie daarin totaal de mist in gaat. Daarnaast heb ik het ook gebruikt voor troubleshooting om te vinden wat fout kan zijn. Zoals mijn bestanden eens laten lezen voor syntax fouten of misschien dat ik gewoonweg iets over het hoofd heb gezien waardoor bepaalde uitwerking niet werkt. Ik heb het wel vaak gebruikt als tool om zaken sneller gedaan te krijgen met een kritisch oog, omdat ik altijd eerst lees wat als antwoord wordt gegenereert.
Als ik iets niet helemaal begreep vroeg ik dan voor soms op andere manier uit te leggen van bepaald onderwerp, hierdoor snap ik zaken beter.

### ChatGPT

**Prompt:**

```txt
2.4.4. SSL certificate

Nowadays, a webserver is not complete without supporting HTTPS. This means that the server should have an SSL certificate installed. The default installation of Apache already has a self-signed certificate, but in production use, you would install a certificate from a trusted certificate authority (CA). For this assignment, we will simulate the installation of an SSL certificate, but we'll create one that is self-signed.

The creation of a certificate should not be automated, as it is a step that is performed only once. However, the installation of the certificate can be automated. The role bertvv.httpd supports the installation of a certificate. The role documentation explains how to do this.

So, install the necessary tools to generate an SSL certificate, create it, and copy the generated files to the correct location in your Ansible project tree. Then modify the playbook or hosts_vars to install the certificate. Finally, verify that the certificate is installed correctly by opening the website with HTTPS.

Probeer zoveel mogelijk via ansible te doen, aangezien dat de hoofdtaak is van de opdracht.
```

**Antwoord:**

Perfect aanpak 👏 — je denkt helemaal in de juiste richting: hoewel de **creatie** van het certificaat manueel moet gebeuren (omdat het eenmalig is), kunnen we **alles er rond** (installatie, configuratie, permissies, activatie van HTTPS) wél met Ansible doen.

Ik geef je hieronder een **volledig plan + voorbeeldcode**, zodat je dit correct integreert in jouw bestaande setup met de **bertvv.httpd**-rol en jouw bestaande playbook.

---

## 🧭 Overzicht van wat je moet doen

1. **Installeer SSL-tools** (zodat je lokaal een certificaat kunt aanmaken).
2. **Genereer zelfgesigneerde certificaatbestanden** (`.crt`, `.key`).
3. **Plaats de bestanden in jouw Ansible project** onder `ansible/files/ssl/`.
4. **Pas je `host_vars/srv100.yml` aan** zodat `bertvv.httpd` weet waar ze staan.
5. **Voer het playbook uit**, controleer of `/etc/httpd/conf.d/ssl.conf` actief is.
6. **Verifieer met browser of curl** via HTTPS.

---

## 🧩 STAP 1 — SSL tools installeren via Ansible

Voeg dit toe aan `rhbase_install_packages` in `host_vars/srv100.yml`:

```yaml
rhbase_install_packages:
  - mod_ssl
  - openssl
```

> `mod_ssl` zorgt dat Apache HTTPS kan gebruiken
> `openssl` is nodig om lokaal een certificaat te genereren

---

## 🧩 STAP 2 — Zelf een certificaat genereren (eenmalig)

Voer dit **op je Ansible control machine** uit (niet op srv100):

```bash
mkdir -p ansible/files/ssl
cd ansible/files/ssl

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout mysite.key \
  -out mysite.crt \
  -subj "/C=BE/ST=Oost-Vlaanderen/L=Gent/O=HOGENT/OU=TI/CN=172.16.128.100"
```

> Dit maakt:
>
> - `mysite.key` → privésleutel
> - `mysite.crt` → zelfgesigneerd certificaat

Beide bestanden komen terecht in `ansible/files/ssl/`.

---

## 🧩 STAP 3 — Integreer in `host_vars/srv100.yml`

Voeg dit toe **onderaan je srv100.yml**:

```yaml
httpd_ssl:
  - certificate_file: files/ssl/mysite.crt
    certificate_key_file: files/ssl/mysite.key
```

> Deze variabelen worden rechtstreeks opgepikt door de rol `bertvv.httpd`
> (mits die rol in jouw playbook staat, wat het geval lijkt te zijn)

---

## 🧩 STAP 4 — Controle in `site.yml`

Controleer dat `bertvv.httpd` als rol aanwezig is.
Als het er nog niet in staat, voeg dit toe bij je `roles` sectie:

```yaml
roles:
  - bertvv.rh-base
  - bertvv.httpd
```

---

## 🧩 STAP 5 — Playbook uitvoeren

Run:

```bash
ansible-playbook -i inventory.yml site.yml
```

Na afloop kun je op de target host controleren:

```bash
sudo ls -l /etc/pki/tls/certs/
sudo ls -l /etc/pki/tls/private/
sudo systemctl restart httpd
```

---

## 🧩 STAP 6 — Test

Met je browser of curl:

```bash
curl -k https://172.16.128.100
```

> `-k` negeert de self-signed waarschuwing.
> Je zou je PHP-testpagina moeten zien verschijnen, ditmaal via HTTPS.

---

## ✅ Samenvattend

| Doel                    | Locatie / Actie                        |
| ----------------------- | -------------------------------------- |
| SSL tools installeren   | `rhbase_install_packages`              |
| Certificaat genereren   | `openssl` → `ansible/files/ssl/`       |
| Installatie via Ansible | `httpd_ssl:` in `host_vars/srv100.yml` |
| Rol die dit uitvoert    | `bertvv.httpd`                         |
| Test                    | `curl -k https://<ip>` of browser      |

---

Wil je dat ik je ook **de exacte `site.yml` en `srv100.yml` toon met alles erin** (inclusief dit SSL-stuk en de vorige database-taken), zodat je het gewoon kunt kopiëren en aanpassen

**Prompt:**

```txt
TASK [bertvv.bind : Main BIND config file] **********************************************************************************************************************************************************************
[DEPRECATION WARNING]: Use 'ansible.utils.ipaddr' module instead. This feature will be removed from ansible.netcommon in a release after 2024-01-01. Deprecation warnings can be disabled by setting
deprecation_warnings=False in ansible.cfg.
fatal: [srv001]: FAILED! => {"changed": false, "checksum": "9ad5a99bea93a79cb9c703bd62068c4bcd9f6205", "exit_status": 1, "msg": "failed to validate", "stderr": "", "stderr_lines": [], "stdout": "/home/vagrant/.ansible/tmp/ansible-tmp-1761741968.2788808-4663-264812206014141/source:21: option 'dnssec-enable' is obsolete and should be removed \n/home/vagrant/.ansible/tmp/ansible-tmp-1761741968.2788808-4663-264812206014141/source:21: boolean expected near '[False]'\n", "stdout_lines": ["/home/vagrant/.ansible/tmp/ansible-tmp-1761741968.2788808-4663-264812206014141/source:21: option 'dnssec-enable' is obsolete and should be removed ", "/home/vagrant/.ansible/tmp/ansible-tmp-1761741968.2788808-4663-264812206014141/source:21: boolean expected near '[False]'"]}
```

**Antwoord:**

Ah, dit is een typische fout bij **BIND role configuratie** — het zegt het eigenlijk vrij duidelijk:

```vbnet
option 'dnssec-enable' is obsolete and should be removed
boolean expected near '[False]'
```

### 🔹 Wat er misgaat

1. **`dnssec-enable` optie is verouderd**

   - Nieuwere versies van BIND negeren `dnssec-enable` of accepteren het niet meer.
   - Je hoeft dit **helemaal niet** in `srv001.yml` te zetten.

2. **Boolean in YAML verkeerd geformatteerd**

   - Je hebt waarschijnlijk iets als `[False]` staan in `srv001.yml`
   - BIND/Ansible verwacht **`true` of `false`**, niet `[False]` of `["False"]`.

Voorbeeld van een fout:

```yaml
bind_dnssec: [False] # ❌ Fout
```

Moet zijn:

```yaml
bind_dnssec: false # ✅ Correct
```

---

### 🔹 Oplossing

1. Open `ansible/host_vars/srv001.yml`
2. Zoek de regel met `bind_dnssec` of `dnssec-enable`
3. Pas aan:

```yaml
# oude regel verwijderen of aanpassen
# bind_dnssec: [False]

# correcte boolean
bind_dnssec: false
```

4. Zorg dat er **geen andere opties meer staan die obsolete zijn**.

   - `dnssec-enable` en `dnssec-validation` zijn vaak de boosdoeners.
   - Als je caching-only server maakt, kan je **DNSSEC volledig weglaten**.

---

### 🔹 Test opnieuw

```bash
ansible-playbook -i inventory.yml --limit srv001 site.yml
```

Als het goed is, zou de playbook **nu wél BIND configureren zonder error**.

---

💡 Tip: voor caching-only DNS hoef je **DNSSEC niet te configureren**, laat het weg. Alleen recursion, forwarders en allow-query zijn nodig.

---

Als je wilt, kan ik een **werkend voorbeeld van `srv001.yml`** maken speciaal voor een caching-only server, zodat je meteen verder kan met je checks. Wil ik dat doen?
