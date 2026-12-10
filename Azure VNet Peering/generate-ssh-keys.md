## Generate SSH Keys

In this project, I generated the SSH keys manually with PowerShell, so the private keys never enter Terraform state.

- Go to the folder that contains the Terraform files for this project:-
-  Generate one key pair for each VM:

   ```powershell
   ssh-keygen -t rsa -b 4096 -f id1_rsa
   ssh-keygen -t rsa -b 4096 -f id2_rsa
   ```

   When prompted for a passphrase, enter one (recommended) or press Enter to skip it.

- Each command creates two files:

   | File | Type | Used for |
   |---|---|---|
   | `id1_rsa` | Private key | Logging in to vm1 with `ssh -i` (never share or commit) |
   | `id1_rsa.pub` | Public key | Read by Terraform and installed on vm1 |
   | `id2_rsa` | Private key | Logging in to vm2 |
   | `id2_rsa.pub` | Public key | Read by Terraform and installed on vm2 |

- Terraform reads only the public keys:

   ```hcl
   admin_ssh_key {
     username   = "vm1-machine"
     public_key = file("${path.module}/id1_rsa.pub")
   }
   ```

- After deployment, log in with the matching private key:

   ```powershell
   ssh -i .\id1_rsa vm1-machine@<vm1-public-ip>
   ```
