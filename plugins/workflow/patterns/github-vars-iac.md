# Pattern: GitHub variables, secrets, deploys, and IaC

The project `CLAUDE.md` or a playbook names the fixed values for the setup. Examples are the environment names, the variable names, the workflow file names, the deploy roles, and the resources that the template owns.

## GitHub Environments

One GitHub Environment per deploy target, for example `dev` and `prod`. Each deploy job sets `environment: ${{ inputs.environment || '<default>' }}`. Settings live at Settings > Environments > `<env>`.

| Kind | Use for | Read as |
| --- | --- | --- |
| Variable | IDs and names that are not credentials: for example client, tenant, and subscription IDs, resource group names, object IDs, endpoints, feature flags | `vars.NAME` |
| Secret | Credentials: for example database passwords and API keys | `secrets.NAME` |

- Never put a credential in a variable. Never put a secret in the repo, the IaC parameter file, or a workflow file.
- The header comment of each workflow lists every variable and secret it needs, with a one-line meaning. Keep that header true when you add or remove one.
- Claude does not set variables or secrets. Claude tells the human the name, the meaning, the source of the value, and the Environment. See the Hard stops in the workflow rules.

## Cloud login

- Use OIDC federated credentials with the cloud login action and `permissions: id-token: write`. No long-lived cloud secret.
- The deploy identity has a federated credential for the repo and Environment. The project `CLAUDE.md` or a playbook names the roles it needs.

## Workflow shape

- The CI workflow runs on pull requests. It cancels superseded runs.
- The deploy workflow runs after CI passes on the default branch (`workflow_run`). It detects which area changed. It then runs infrastructure first, and the application deploys after.
- The deploy workflows are reusable (`workflow_call`) and runnable alone (`workflow_dispatch` with an environment picker).
- Deploys use `concurrency` per environment with `cancel-in-progress: false`. An in-flight deploy is never cancelled.
- Images build server-side. The runner needs no private network access to build.
- The project `CLAUDE.md` or a playbook names the workflow files, the build command, and the app settings that deploys set.

## Infrastructure as code (Bicep)

- Source of truth: one template. The parameter file holds non-secret defaults and placeholders only.
- Secrets and identity IDs arrive as inline `--parameters` or from GitHub. They override the placeholders.
- Always run `az deployment group what-if` before `create`. Read the what-if for deletes and replaces.
- Resource names follow one convention, built from the environment name. Do not hard-code an environment in a name.
- If a playbook covers the target environment, follow its ownership split. Keep resources that other teams own out of the template.
- A new setting for a resource that another team owns goes through that team or a deploy workflow step. It never goes into the template.

## When you add a setting, variable, or secret

1. Add it to the code with a safe default or a clear startup error.
2. Add it to the env example files of the project.
3. Add it to the table in the IaC README if it is an IaC input.
4. Add it to the header of each workflow that uses it.
5. Tell the human what to create in each Environment. Do not create it.
