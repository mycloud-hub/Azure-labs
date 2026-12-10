**Connect and test:**
- Open the VM → **Overview** and copy the **Public IP address** and the **Private IP address** of each VM.
- From your PC, open PowerShell:

   ```powershell
   ssh -i .\vm1-key.pem vm1-machine@<vm1-public-ip>
   ```
- On the first connection, type `yes` when asked to trust the host. The prompt changes to `vm1-machine@vm1-peer:~$`, which means you are inside VM1.
- Inside vm1, ping vm2's **private** IP:

   ```bash
   ping <vm2-private-ip>
   ```
- Replies confirm the peering works.
