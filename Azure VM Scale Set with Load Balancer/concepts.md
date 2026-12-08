
**Resource Group:**
- Logical container for all resources, so everything can be deleted together 

**Virtual Network:**
- Private network for Azure Resources
- Network isolation
- Communication between resources
  
**Subnet:**
- It divides a Virtual Network into smaller logical networks.
- Network segment that holds the VMSS instances
- Azure reserves 5 addresses in every subnet, so a /20 gives 4,091 usable IPs, not 4,096.

**Network Security Group:**
-	Subnet-level firewall
-	It allows/deny the traffic at subnet level to reach the VM - Inbound allow: 80 (HTTP), 443 (HTTPS), 22 (SSH)
-	Once NSG rules are created, associate the NSG with the subnet. so that every inbound and outbound packet for any VM in that subnet is checked against the NSG rules
-	each rule has a priority (lower number is checked first), and that NSGs are stateful, so reply traffic is allowed automatically.

**Public IP:**
-	This is the address on the internet that people use to reach your application, for example 20.x.x.x.
-	Your VMs have no public IPs of their own, so everything from outside enters through this single address

**Load Balancer:**
- Distributes inbound traffic across VMs
- A traffic distributor that sits in front of your VMs. Instead of every user hitting one VM (which could get overloaded or fail), the load balancer spreads requests across several.
- If you have 3 VMs, each handles roughly a third of the traffic.
- it works at Layer 4 (TCP/UDP), and that traffic is shared roughly evenly (it's based on connection details, not strict rotation)

**Frontend IP configuration:**
-	Connects the public IP to the load balancer
-	A load balancer has no internet address by default. The frontend configuration says "this load balancer answers on this public IP." Without it, nothing from the internet can reach the load balancer.

**Backend pool:**
- The set of VMs that receive traffic
- Traffic goes from the load balancer into this pool.
- You don't add VMs by hand: the scale set registers each VM when it's created and removes it when it's deleted.
-  So when autoscaling adds a 4th VM, it automatically starts receiving traffic.

**Health probe:**
- Detects unhealthy VMs and stops sending traffic to them	- TCP port 80
- The load balancer needs to know which VMs are working. The probe checks which VMs are healthy and which are unhealthy.
- If the VM healthy, it keeps receiving traffic.
- If it is unhealthy, the load balancer stops sending users to it
- When it recovers, it's added back automatically to the load balancer
- a TCP probe only checks that port 80 accepts connections, not that the web page works. An HTTP probe checks for a proper response.

**Load Balancer rules:**
- Forward the incoming traffic from frontend IP and port to the backend pool
- A rule tells the load balancer what to do with traffic arriving on a certain port: "traffic arriving at the frontend on port 80, forward to the backend pool on port 80."

**Inbound NAT rule:**
- Gives direct SSH access to one specific VM through the load balancer's public IP
- Frontend ports 50000 to 50119 map to backend port 22 on the VMs, so each port leads to a different VM
- A load balancer rule lets the load balancer choose any healthy VM, so you can't control which one you reach. A NAT rule lets you choose the VM by choosing the frontend port
- Azure assigns the ports to instances automatically, so run hostname after connecting to confirm which VM you reached

**Public IP (NAT GW):**
-	Source IP for all outbound traffic
-	Your VMs have no public IPs, which keeps them private and secure. But they still need the internet.

**NAT Gateway:**
- Gives private VMs outbound-only internet access, and nobody on the internet can start a connection in through it
- Example: userdata.sh runs apt-get install nginx at first boot, which needs the internet, and a VM with no public IP can't do that alone
- Two associations are needed:
- Attach the public IP to the NAT gateway, so it has an internet address
- Attach the NAT gateway to the subnet, so every VM in the subnet (including autoscaled ones) sends outbound traffic through it

**VM Scale Set:**
-	A group of identical VMs managed as one unit, created from the same image and settings
- let's say 3 initial instances, Ubuntu 22.04, placed in the subnet with no public IPs
- Registers each VM in the load balancer's backend pool automatically
- Uses userdata.sh (custom data) to install nginx at first boot through cloud-init
- Logs in with an SSH key, with no passwords
- Instances are added or removed by autoscale, and every new VM gets the same setup

**Autoscale:**
- Adjusts the number of VMs automatically based on CPU load
- Scale out: average CPU above 80% over 5 minutes, so add 1 VM
- Scale in: average CPU below 10% over 5 minutes, so remove 1 VM
- Limits: minimum 1, default 2, maximum 5
- The scale set starts with 3 VMs. The default of 2 is a fallback used only when metrics aren't available
- Why it matters: handles traffic spikes and saves cost when traffic is low
- 
