# Lab Report: Monitoring

## 3.1. Install prerequisites

Installeren van collection prometheus.prometheus adhv requirements.yml, dus plaats prometheus.prometheus onder collections in dit yaml bestand:

```yaml
# requirements.yml
---
roles:
  - name: bertvv.rh-base
  - name: bertvv.httpd
  - name: bertvv.bind
  - name: bertvv.dhcp

collections:
  - name: vyos.vyos
  - name: prometheus.prometheus
```

Voer het volgende uit op de control VM:

```bash
[vagrant@control ~]$ cd /vagrant/ansible/
[vagrant@control ansible]$ ansible-galaxy install -r requirements.yml
Starting galaxy role install process
[WARNING]: - bertvv.rh-base (v4.0.4) is already installed - use --force to change version to unspecified
[WARNING]: - bertvv.httpd (v2.0.1) is already installed - use --force to change version to unspecified
[WARNING]: - bertvv.bind (v5.1.0) is already installed - use --force to change version to unspecified
[WARNING]: - bertvv.dhcp (v3.2.0) is already installed - use --force to change version to unspecified
Starting galaxy collection install process
Process install dependency map
Starting collection install process
'vyos.vyos:4.1.0' is already installed, skipping.
'ansible.netcommon:5.3.0' is already installed, skipping.
'ansible.utils:2.12.0' is already installed, skipping.
Downloading https://galaxy.ansible.com/api/v3/plugin/ansible/content/published/collections/artifacts/prometheus-prometheus-0.27.4.tar.gz to /home/vagrant/.ansible/tmp/ansible-local-3504lxketgyy/tmpo6jljtc5/prometheus-prometheus-0.27.4-9nc7pbnw
Installing 'prometheus.prometheus:0.27.4' to '/home/vagrant/.ansible/collections/ansible_collections/prometheus/prometheus'
prometheus.prometheus:0.27.4 was installed successfully
'community.general:7.5.2' is already installed, skipping.
```

## 3.2. Install Node Exporter

Voeg volgende regels toe aan site.yml om node-exporter te installeren:

```yml
- name: Install Node Exporter
  hosts: servers
  tags: node_exporter
  tasks:
    - name: Open firewall port for Node Exporter
      ansible.posix.firewalld:
        port: 9100/tcp
        permanent: true
        immediate: true
        state: enabled
      become: true
  roles:
    - prometheus.prometheus.node_exporter
```

Voer in control VM `ansible-playbook -i inventory.yml site.yml` uit.

Test met curl of de poort bereikbaar is van node-exporter:

```bash
curl http://172.16.128.3:9100/metrics # Vb: srv003 VM check node-exporter poort open
# IP adres veranderen naar die van andere VM en je checkt of de poort van node-exporter bereikbaar is op die VM.
```

OF in browser: `http://172.16.128.3:9100/metrics`.

## 3.3. Set up the monitoring server

Om server 4 toe te voegen, plaats je volgende regels in vagrant-hosts.yml:

```yml
- name: srv004
  ip: 172.16.128.4
  netmask: 255.255.0.0
```

inventory.yml

```yaml
srv004:
  ansible_host: 172.16.128.4
  ansible_ssh_private_key_file: ~/.ssh/srv004_key
```

Voordat dit werkt moet er eerst nog de ssh key van virtualbox map gekopieerd worden naar map waar Ansible aan kan. Plaats daarvoor het volgende in control.sh:

```bash
declare -A VM_IPS=(
  ["control"]="172.16.128.253"
  ["srv001"]="172.16.128.1"
  ["srv002"]="172.16.128.2"
  ["srv003"]="172.16.128.3"
  ["srv004"]="172.16.128.4" # voeg srv004 toe aan deze lijst
  ["srv100"]="172.16.128.100"
  ["r001"]="172.16.255.254"
)
```

### 3.3.1 Scraping metrics from other VMs

Maak in de map host_vars het bestand `srv004.yml` aan, om prometheus te installeren op srv004 moet het volgende in `srv004.yml` staan:

```yml
# /host_vars/srv004.yml
---
prometheus_scrape_configs:
  - job_name: "node_exporter"
    metrics_path: "/metrics"
    static_configs:
      - targets:
          - "172.16.128.1:9100" # srv001
          - "172.16.128.2:9100" # srv002
          - "172.16.128.3:9100" # srv003
          - "localhost:9100" # srv004
          - "172.16.128.100:9100" # srv100
```

Check met `http://172.16.128.4:9090` in browser of prometheus bereikbaar is.

### 3.3.2 Using our own DNS server - Ansible as an orchestration tool

Maak `set-dns.yml`:

```yml
# set-dns.yml
---
- name: Configure all VMs to use our DNS servers
  hosts: servers
  become: true
  vars:
    dns_servers:
      - 172.16.128.1 # srv001 - Primary DNS
      - 172.16.128.2 # srv002 - Secondary DNS

  tasks:
    - name: Ensure DNS servers are configured in resolv.conf
      ansible.builtin.lineinfile:
        path: /etc/resolv.conf
        regexp: "^nameserver"
        line: "nameserver {{ item }}"
        state: present
        create: true
      loop: "{{ dns_servers }}"

    - name: Remove any other nameservers (like default ones)
      ansible.builtin.lineinfile:
        path: /etc/resolv.conf
        regexp: '^nameserver (?!172\.16\.128\.(1|2))'
        state: absent

    - name: Ensure search domain is set
      ansible.builtin.lineinfile:
        path: /etc/resolv.conf
        regexp: "^search"
        line: "search infra.lan"
        state: present
        create: true

    - name: Test DNS resolution
      ansible.builtin.command:
        cmd: "host srv001.infra.lan"
      register: dns_test
      changed_when: false
      failed_when: dns_test.rc != 0

    - name: Show DNS test result
      ansible.builtin.debug:
        msg: "DNS resolution test: {{ dns_test.stdout }}"
```

Uitvoeren gebeurd met volgende commando: `ansible-playbook -i inventory.yml set-dns.yml`

Voeg aan `site.yml` toe:

```yml
- name: Configre srv004
  hosts: srv004
  become: yes
  roles:
    - bertvv.rh-base
    - prometheus.prometheus.prometheus
  pre_tasks:
    - name: Verwijder oude DNS server in resolv.conf
      ansible.builtin.command: sudo sed -i '/nameserver/d' /etc/resolv.conf
    - name: Resolve.conf aanpassen met correcte nameservers # backup + main DNS server
      ansible.builtin.copy:
        dest: /etc/resolv.conf
        content: |
          nameserver 172.16.128.1
          nameserver 172.16.128.2
      become: true
```

`srv004.yml` aanpassen van IP -> domein naam:

```yml
# /host_vars/srv004.yml
---
prometheus_scrape_configs:
  - job_name: "node_exporter"
    metrics_path: "/metrics"
    static_configs:
      - targets:
          - "srv001.infra.lan:9100" # srv001
          - "srv002.infra.lan:9100" # srv002
          - "srv003.infra.lan:9100" # srv003
          - "localhost:9100" # srv004
          - "srv100.infra.lan:9100" # srv100
```

## 3.4 Grafana dashboard

`requirements.yml`:

```yml
# requirements.yml
---
roles:
  - name: bertvv.rh-base
  - name: bertvv.httpd
  - name: bertvv.bind
  - name: bertvv.dhcp

collections:
  - name: vyos.vyos
  - name: prometheus.prometheus
  - name: grafana.grafana.grafana # deze toevoegen voor grafana
```

Toevoegen aan `site.yml`:

```yml
- name: Install and configure Grafana
  hosts: srv004
  become: yes
  vars:
    # Grafana variabelen
    grafana_version: 10.3.4
    grafana_install_method: repo
    grafana_repo_gpg_key_install: false # Disable GPG key check (workaround voor issue)
    grafana_use_provisioning: true

    # Admin gebruiker
    grafana_security:
      admin_user: admin
      admin_password: "admin123"

    # Data sources
    grafana_datasets:
      - name: Prometheus
        ds_type: prometheus
        access: proxy
        url: "http://localhost:9090"
        is_default: true

    # Firewall
    rhbase_firewall_allow_ports:
      - port: 3000/tcp

  pre_tasks:
    - name: Create custom Grafana repo without GPG check (workaround)
      ansible.builtin.template:
        src: grafana.repo.j2
        dest: /etc/yum.repos.d/grafana.repo
        mode: "0644"
      when: grafana_repo_gpg_key_install == false

    - name: Clean yum cache
      ansible.builtin.command:
        cmd: yum clean all
      changed_when: false

  roles:
    - bertvv.rh-base
    - grafana.grafana

  tasks:
    - name: Ensure Grafana is running and enabled
      ansible.builtin.systemd:
        name: grafana-server
        state: started
        enabled: true
        daemon_reload: true

    - name: Test Grafana web interface
      ansible.builtin.uri:
        url: "http://localhost:3000/api/health"
        method: GET
        status_code: 200
        timeout: 30
      register: grafana_test
      until: grafana_test.status == 200
      retries: 10
      delay: 5

    - name: Show Grafana status
      ansible.builtin.debug:
        msg: "Grafana is running on http://{{ ansible_host }}:3000"
```

Maak de map templates en daarin het bestand `grafana.repo.j2`:

```yml
# templates/grafana.repo.j2
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=0
enabled=1
gpgcheck=0
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
exclude=*beta*
```

srv004.yml:

```yml
# Voeg toe aan bestaande firewall config:
rhbase_firewall_allow_services:
  - prometheus
  - grafana

# Grafana provisioning (automatische dashboards)
grafana_provisioning_datasources:
  - name: "prometheus.yml"
    datasources:
      - name: "Prometheus"
        type: "prometheus"
        access: "proxy"
        url: "http://localhost:9090"
        is_default: true

grafana_provisioning_dashboards:
  - name: "node_exporter.yml"
    options:
      path: /etc/grafana/provisioning/dashboards
    dashboards:
      - name: "Node Exporter Full"
        gnet_id: 1860
        revision: 26
        org_id: 1
```

Open in browser: `http://srv004:3000` (of 172.16.128.4:3000) om Grafana dashboard in te stellen.
Ga naar add dashboard, import dashboard met ID: 1860 voor node exporter toe.

Volgende afbeeldingen zijn op host genomen, daarom is het op IP adres in de browser geopend.

![Grafana - Node exporter dashboard](img/report3-img/node-exporter.png)
![Grafana - Bind DNS dashboard](img/report3-img/bind-dns.png)
![Overzicht dashboards](img/report3-img/overzicht.png)

## Extra

### Mysqld-exporter

site.yml

```yaml
- name: Install mysqld Exporter
  hosts: srv100
  tags: mysqld_exporter
  tasks:
    - name: Open firewall port for mysqld_exporter
      ansible.posix.firewalld:
        port: 9104/tcp
        permanent: true
        immediate: true
        state: enabled
      become: true
  roles:
    - prometheus.prometheus.mysqld_exporter
```

In srv004.yml

```yml
prometheus_scrape_configs:
# ...
  - job_name: "mysqld_exporter"
      metrics_path: "/metrics"
      static_configs:
        - targets:
            - "srv100.infra.lan:9104"
```

Voeg dashboard met ID: 14057 toe voor mysql metrics te zien.

### Bind exporter

site.yml

```yml
- name: Install Bind Exporter
  hosts: srv001, srv002
  tags: bind_exporter
  tasks:
    - name: Open firewall port for bind_exporter
      ansible.posix.firewalld:
        port: 9119/tcp
        permanent: true
        immediate: true
        state: enabled
      become: true
  roles:
    - prometheus.prometheus.bind_exporter
```

srv004.yml

```yml
prometheus_scrape_configs:
# ...
  - job_name: "bind_exporter"
      metrics_path: "/metrics"
      static_configs:
        - targets:
            - "srv001.infra.lan:9119"
            - "srv002.infra.lan:9119"
```

Voeg dashboard ID: 1666 toe.

## Resources

List all sources of useful information that you encountered while completing this assignment: books, manuals, HOWTO's, blog posts, etc.

- https://galaxy.ansible.com/ui/repo/published/grafana/grafana/docs/
- https://grafana.com/docs/grafana/latest/visualizations/dashboards/build-dashboards/view-dashboard-json-model/
- https://github.com/mlabouardy/grafana-dashboards/blob/master/mysql/dashboard.json
- https://grafana.com/grafana/dashboards/
