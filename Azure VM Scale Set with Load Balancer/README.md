 # Scalable Web Infrastructure on Azure using VM Scale Sets, Load Balancer & NAT Gateway

A highly available, auto-scaling web tier on Azure, built in the Azure Portal and automated with Terraform.

**Overview**

This project deploys a Virtual Machine Scale Set (VMSS) with 3 VMs behind a Public Standard Load Balancer. It provides:

- HTTP access through the load balancer (HTTPS port 443 is allowed in the NSG; serving HTTPS requires a certificate)
- SSH access to individual VMs through inbound NAT rules
- Outbound internet connectivity through a NAT Gateway
- Automatic scaling based on CPU utilization

**Project Highlights**

- Designed and deployed a highly available, auto-scaling web tier on Azure, first building it manually in the Azure Portal to understand each component, then automating it with Terraform
- Provisioned the full stack as code: resource group, VNet and subnet (10.0.0.0/16), NSG rules for HTTP, HTTPS and SSH, Standard Load Balancer with health probe, and a Virtual Machine Scale Set of Ubuntu VMs with no public IPs
- Configured a NAT Gateway for secure outbound internet access and load balancer inbound NAT rules for per-instance SSH
- Implemented CPU-based autoscaling (scale out above 80%, scale in below 10%; 1 to 5 instances) using Azure Monitor and bootstrapped web servers at first boot with cloud-init custom data

## How Traffic Flows

**Inbound (web traffic)**

1. A user opens `http://<load-balancer-public-ip>`.
2. The request reaches the load balancer's **public IP**, which is attached to the **frontend IP configuration**.
3. A **load balancing rule** matches the port (80 or 443) and forwards the request to the **backend pool**.
4. The load balancer picks a healthy VM (determined by the **health probe**) and delivers the request to it.
5. The **NSG** on the subnet allows ports 80, 443 and 22 and blocks everything else.

**Inbound (SSH to a specific VM)**

The load balancer normally spreads traffic across all VMs, so you can't choose which VM you land on. A NAT rule gives each VM its own port on the same public IP. 

An **inbound NAT rule** maps a range of load balancer ports (50000 to 50119) to port 22 on individual instances. Connecting to `<LB-IP>:50000` lands on one instance, `50001` on another, and so on.

```text
You ──► LB public IP:50000 ──► VM 1, port 22 
You ──► LB public IP:50001 ──► VM 2, port 22 
You ──► LB public IP:50002 ──► VM 3, port 22
```

**Outbound (VMs to the internet)**

VMs have no public IPs. When a VM needs the internet (for example `apt install nginx`), its traffic leaves through the **NAT Gateway** using the NAT gateway's own static public IP.

```text
VM 1 |-
VM 2 |-──► NAT gateway (its own public IP) ──► Internet 
VM 3 |-
```

Websites the VMs contact see the NAT gateway's IP, not the VMs' private addresses. It doesn't accept connections initiated from the internet, so you can't SSH in through it.
