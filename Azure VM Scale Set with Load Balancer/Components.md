| #	| Resource |	Purpose |	Key settings |
| :-- | :-- | :-- | :-- |
| 1	| Resource Group	| Logical container for all resources, so everything can be deleted together	| Region set |
| 2	| Virtual Network	| Private network for the project	| 10.0.0.0/16 (65,536 addresses) |
| 3	| Subnet | Network segment that holds the VMSS instances	| 10.0.0.0/20 (4,096 addresses) |
| 4	| Network Security Group |	Subnet-level firewall	| Inbound allow: 80 (HTTP), 443 (HTTPS), 22 (SSH)|
| 5	| NSG-Subnet association	| Applies the NSG rules to every VM in the subnet|
| 6	| Public IP (LB) |	The single entry point from the internet	| Standard SKU, static|
| 7	| Load Balancer	| Distributes inbound traffic across VMs	| Standard SKU, public frontend|
| 8	| Frontend IP configuration |	Binds the public IP to the load balancer|
| 9	| Backend pool	| The set of VMs that receive traffic	| Populated automatically by the VMSS|
| 10	| Health probe	| Detects unhealthy VMs and stops sending traffic to them	| TCP port 80|
| 11	| LB rules	| Link frontend IP and port to the backend pool |	80 to 80, 443 to 443; outbound SNAT disabled|
| 12	| Inbound NAT rule |	Direct SSH access to individual VMs through the LB	| Frontend 50000 to 50119, backend port 22|
| 13	| Public IP (NAT GW) |	Source IP for all outbound traffic	| Standard SKU, static|
| 14	| NAT Gateway	| Outbound-only internet access for private VMs |	Idle timeout 10 minutes|
| 15	| NAT GW associations |	Public IP attached to the NAT gateway, and NAT gateway attached to the subnet|	
| 16	| VM Scale Set |	Group of identical VMs managed as one unit	| 3 initial instances, Ubuntu 22.04|
| 17	| Custom data (userdata.sh) |	Installs nginx and creates the demo page at first boot |	Runs through cloud-init|
| 18	| Autoscale	Adjusts instance count based on CPU	| Min 1, default 2, max 5|
