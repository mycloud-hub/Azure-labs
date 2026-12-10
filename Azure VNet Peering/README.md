# Azure VNet Peering

Private, cross-network connectivity on Azure using VNet peering, built in the Azure Portal and automated with Terraform.

**Overview**

This project deploys two peered Virtual Networks, each hosting an Ubuntu VM. It provides:
- Private VM-to-VM communication across the two Virtual Networks over the Microsoft backbone, with no VPN or internet path
- SSH access to each VM, restricted to my own public IP through an NSG rule
- ICMP (ping) allowed only from inside the virtual network, so the peering can be tested without exposing the VMs
- Key-based authentication only, with a separate SSH key pair for each VM

**Project Highlights**

- Designed and deployed a two-VNet network topology on Azure, first building it manually in the Azure Portal to understand each component, then automating it with Terraform
- Provisioned the full stack as code: resource group, two VNets with non-overlapping address spaces, and VNet peering configured in both directions, which Azure requires for traffic to flow
- Deployed two Ubuntu 22.04 LTS VMs with Standard SKU static public IPs, secured with SSH key authentication and no passwords, using a separate key pair per VM
- Secured access with a Network Security Group attached to both NICs, allowing SSH (port 22) only from my own public IP (/32) and ICMP only from the VirtualNetwork service tag, which covers the VNet and its peered networks
- Validated the peering by logging in to one VM and pinging the other over its private IP

**Traffic Flow**

**Admin access: my PC to a VM (SSH)**

1. I run `ssh` from my PC to the VM's **Standard static public IP**, using the private key.
2. The traffic reaches the **NSG** attached to the VM's NIC. The `allow-ssh` rule (priority 100) permits TCP port 22 only from my public IP (`/32`). Every other source is dropped.
3. The NIC passes the connection to the VM.
4. The VM checks my key against the public key in `authorized_keys` (installed by Terraform or the Portal) and opens a shell.

**VM-to-VM: vm1 to vm2 over the peering (ping)**

1. From inside vm1 (`10.0.0.x`), I ping vm2's **private** IP (`10.1.0.x`).
2. Azure finds a system route for `10.1.0.0/16` with next hop **VNet peering**, so the packet goes to vnet2 over the Microsoft backbone and never touches the public internet.
3. The NSG on vm2's NIC evaluates the packet. The source belongs to the `VirtualNetwork` service tag, which includes peered networks, so the `allow-icmp-vnet` rule (priority 110) permits it.
4. vm2 replies. Replies to allowed traffic are permitted automatically, so the path works in both directions.

**Outbound internet from a VM**

1. A VM sends traffic to the internet (for example `apt update`).
2. The NSG's default outbound rule (`AllowInternetOutBound`) allows it.
3. The traffic leaves through the VM's own **public IP**, and the reply returns on the same path.

**Rules summary**

| Source | Destination | Port / Protocol | Result |
|---|---|---|---|
| My public IP | Either VM (public IP) | TCP 22 | Allowed (`allow-ssh`) |
| Any other internet IP | Either VM | Any | Blocked (Standard public IPs are closed by default) |
| vm1 or vm2 (peered range) | The other VM (private IP) | ICMP | Allowed (`allow-icmp-vnet`) |
| vm1 to vm2 | Private IP | TCP 22 | Blocked (no rule for it) |
| Either VM | Internet | Any | Allowed (default outbound rule) |
