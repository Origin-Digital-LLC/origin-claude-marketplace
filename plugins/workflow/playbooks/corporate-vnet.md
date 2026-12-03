# Playbook: environment in the corporate VNet

Scope: one environment per resource group. Names follow `RG-<APP>-<ENV>` with ENV in dev, uat, staging, prod. Values in `<angle brackets>` come from the infrastructure team.

## Who owns what

| We own (in Bicep) | The infrastructure team owns (outside Bicep) |
| --- | --- |
| Key Vault, Log Analytics, App Insights, Storage, Container Registry, Azure SQL, AI Foundry, role assignments | VNet, subnets, NSGs, routes, firewall |
| | Container Apps environment, the apps, the job |
| | Private endpoints, private DNS zones, VNet links |
| | Custom domains and certificate bindings |

Keep everything in the right-hand column out of the template. A Bicep redeploy that declares a VNet-integrated environment as non-VNet fails the deploy or replaces the environment and takes the apps down. Even an `existing` reference to the environment re-asserts infra settings on each deploy.

## Order that works

VNet integration is set at creation. It cannot be added later. The steps below interleave our work and theirs.

1. **Us:** create the resource group. Run the infrastructure deploy. Record the outputs (SQL FQDN, Key Vault URI, registry server, AI endpoint).
2. **Infra:** add private endpoints for those resources. Create the private DNS zones. Link each zone to the VNet. Ask for written confirmation of the link.
3. **Infra:** create the Container Apps environment and the apps in the compute subnet. Each app needs a system-assigned managed identity. Names must match what our deploy workflows look up.
4. **Infra or us:** add custom domains. This comes before certificates.
5. **Infra or us:** bind a certificate to each domain (`SniEnabled`).
6. **Us:** run infrastructure, backend, then frontend deploys. This run is the real test.
7. **Us:** check the result (below).

## Network facts

- Compute subnet: delegated to `Microsoft.App/environments`. Size /27 or larger for workload-profile environments. It cannot be resized later.
- Private endpoints sit in a separate subnet with network policies disabled.
- Each private endpoint needs a private DNS zone linked to the VNet: SQL, Blob, Key Vault, Registry, and Cognitive Services.
- The two subnets need no peering. Traffic inside one VNet is allowed by default.

## What breaks, in order of frequency

1. The private DNS zone is not linked to the VNet. Names resolve to the public IP and the app hangs until a login timeout.
2. An NSG denies outbound traffic inside the VNet on 1433 or 443.
3. The app has no managed identity. The first image pull fails and shows as a provisioning failure.
4. A custom domain has no certificate binding. The app runs but the browser shows a TLS error.
5. Public access on a resource is disabled and `az acr build` from the runner starts to fail. Decide with infra: a self-hosted runner in the VNet, or a network rule. Do not turn public access back on alone.

## Post-deploy checks

- The web URL loads over a valid certificate.
- `/api/health` returns ok. It does not test the database.
- One route that reads the database returns data. This proves the private SQL path.
- `az containerapp logs show` has no login-timeout errors.
- The scheduled job shows its next run.

## Container request form

Infra works from a form per app, not from prose. Fill one for each of: web app, API app, and each job. Put these in the ticket text, because the form has no field for them: the system-assigned identity, and the names of the secrets the app needs. Never put a secret value in the form.
