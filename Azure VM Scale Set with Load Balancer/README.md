Deploying a Virtual Machine Scale Set (VMSS) with 3 VMs behind a Public Standard Load Balancer, configure HTTP/HTTPS access, SSH through inbound NAT, outbound internet connectivity through a NAT Gateway, and automatic scaling based on CPU utilization.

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

You ──► LB public IP:50000 ──► VM 1, port 22 <br>
You ──► LB public IP:50001 ──► VM 2, port 22 <br>
You ──► LB public IP:50002 ──► VM 3, port 22

**Outbound (VMs to the internet)**

VMs have no public IPs. When a VM needs the internet (for example `apt install nginx`), its traffic leaves through the **NAT Gateway** using the NAT gateway's own static public IP.

VM 1 |-<br>
VM 2 |-──► NAT gateway (its own public IP) ──► Internet <br>
VM 3 |-
 

Websites the VMs contact see the NAT gateway's IP, not the VMs' private addresses. It doesn't accept connections initiated from the internet, so you can't SSH in through it.
