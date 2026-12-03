# Pattern: GitHub variables, secrets, deploys, and IaC

## GitHub Environments

One GitHub Environment per deploy target: `dev`, `uat`, `staging`, `prod`. Each deploy job sets `environment: ${{ inputs.environment || 'dev' }}`. Settings live at Settings > Environments > `<env>`.

| Kind | Use for | Read as |
| --- | --- | --- |
| Variable | IDs and names that are not credentials: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, object IDs, model deployment names, endpoints, feature flags | `vars.NAME` |
| Secret | Credentials: `SQL_ADMIN_PASSWORD`, API keys, `ENTRA_CLIENT_ID` | `secrets.NAME` |

- Never put a credential in a variable. Never put a secret in the repo, `main.bicepparam`, or a workflow file.
- The header comment of each workflow lists every variable and secret it needs, with a one-line meaning. Keep that header true when you add or remove one.
- Claude does not set variables or secrets. Claude tells the human the name, the meaning, the source of the value, and the Environment. See the Hard stops in the workflow rules.

## Azure login

- Use OIDC federated credentials with `azure/login@v2` and `permissions: id-token: write`. No long-lived Azure secret.
- The deploy service principal has a federated credential for the repo and Environment. On the resource group it has Contributor, AcrPush, and Key Vault Secrets Officer.

## Workflow shape

- `ci.yml` runs on pull requests and on pushes to the default branches. It cancels superseded runs.
- `deploy.yml` runs after CI passes on the default branch (`workflow_run`). It detects which area changed. It then runs infrastructure first, and backend and frontend after.
- `deploy-infrastructure.yml`, `deploy-backend.yml`, `deploy-frontend.yml` are reusable (`workflow_call`) and runnable alone (`workflow_dispatch` with an environment picker).
- Deploys use `concurrency` per environment with `cancel-in-progress: false`. An in-flight deploy is never cancelled.
- Images build server-side with `az acr build`. The runner needs no private network access to build.
- Deploy workflows set app env vars (`APP_ENV`, `APP_VERSION`, Entra IDs, model deployment) on the running app. They read current values back from the app instead of declaring them in a template.

## Infrastructure as code (Bicep)

- Source of truth: `infrastructure/main.bicep`, resource-group scope. `main.bicepparam` holds non-secret defaults and placeholders only.
- Secrets and identity IDs arrive as inline `--parameters` or from GitHub. They override the placeholders.
- Always run `az deployment group what-if` before `create`. Read the what-if for deletes and replaces.
- Resource names follow one convention, built from the environment name. Do not hard-code an environment in a name.
- Our template owns Key Vault, Log Analytics, App Insights, Storage, Container Registry, Azure SQL, AI Foundry, and their role assignments.
- The infrastructure team owns the VNet, subnets, private endpoints, DNS, the Container Apps environment, the apps, the job, domains, and certificates. Never add these to Bicep. See `playbooks/corporate-vnet.md` in the workflow plugin.
- A new setting for an infra-owned resource goes through the infra team or an `az containerapp ...` step in a deploy workflow. It never goes into the template.

## When you add a setting, variable, or secret

1. Add it to the code with a safe default or a clear startup error.
2. Add it to `.env.example` (and `env.example.js` for the browser).
3. Add it to the `infrastructure/README.md` table if it is an IaC input.
4. Add it to the header of each workflow that uses it.
5. Tell the human what to create in each Environment. Do not create it.
