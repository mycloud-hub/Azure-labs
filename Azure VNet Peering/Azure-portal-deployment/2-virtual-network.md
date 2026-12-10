**Create the two virtual networks:**

Repeat for each VNet:
- Search for **Virtual networks** → **Create**.
- **Basics:** resource group `vnet-rg`, name `vnet1-peer` (then `vnet2-peer`), region **East US**.
- **IP addresses:** set the address space (`10.0.0.0/16` for vnet1, `10.1.0.0/16` for vnet2). Delete the default subnet and **Add a subnet**:
   - vnet1: name `vnet1-peer-subnet`, range `10.0.0.0/24`
   - vnet2: name `vnet2-peer-subnet`, range `10.1.0.0/24`
- **Review + create** → **Create**.

The two address spaces must not overlap, or peering will fail.

**Create the VNet peering:**
- Open `vnet1-peer` → **Settings** → **Peerings** → **Add**.
- **This virtual network:** peering link name `vnet1-peer-vnet2`. Keep *Allow access to remote virtual network* enabled.
- **Remote virtual network:** peering link name `vnet2-peer-vnet1`, virtual network `vnet2-peer`, and keep access allowed.
- **Add**. The portal creates **both directions** in one step.
- Wait until the peering status shows **Connected** on both sides (use **Refresh**).

