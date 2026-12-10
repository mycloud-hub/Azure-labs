**Create the virtual machines:**

Repeat for each VM:
- Search for **Virtual machines** → **Create** → **Azure virtual machine**.
- **Basics:**
   - Resource group: `vnet-rg`, name: `vm1-peer` (then `vm2-peer`), region: **East US**
   - Image: **Ubuntu Server 22.04 LTS - x64 Gen2**
   - Size: `Standard_D2s_v4`
   - Authentication type: **SSH public key**
   - Username: `vm1-machine` (then `vm2-machine`)
   - SSH public key source: **Generate new key pair**, or **Use existing public key** and paste your `.pub` contents. Key pair name: `vm1-key` (then `vm2-key`).
- **Disks:** OS disk type **Standard SSD**.
- **Networking:**
   - Virtual network: `vnet1-peer` (vm2 uses `vnet2-peer`), and select the matching subnet
   - Public IP: **Create new** (`vm1-pip` / `vm2-pip`), SKU **Standard**, assignment **Static**
   - NIC network security group: **None** (you will create one in the next step), or **Basic** and edit it later
- **Review + create** → **Create**.
- If you generated a key pair, **download the private key (`.pem`)** when prompted. It is only shown once.

**Create and attach the network security group:**
- Search for **Network security groups** → **Create**. Name `vm-nsg`, resource group `vnet-rg`, region **East US**.
- Open `vm-nsg` → **Settings** → **Inbound security rules** → **Add**:

   | Setting | SSH rule | ICMP rule |
   |---|---|---|
   | Source | IP Addresses | Service Tag |
   | Source IP / tag | `<your-public-ip>/32` | `VirtualNetwork` |
   | Destination port ranges | `22` | `*` |
   | Protocol | TCP | ICMP |
   | Action | Allow | Allow |
   | Priority | 100 | 110 |
   | Name | `allow-ssh` | `allow-icmp-vnet` |

- Open `vm-nsg` → **Settings** → **Network interfaces** → **Associate**, then pick `vm1-nic` and repeat for `vm2-nic`.

 Find your public IP with `curl.exe -4 ifconfig.me` from PowerShell, not `ipconfig`
