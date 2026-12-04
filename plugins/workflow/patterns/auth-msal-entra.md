# Pattern: sign-in with MSAL and Entra ID

The browser signs in with Microsoft Entra ID through MSAL. The API checks the ID token once, then uses its own server session. Use this pattern when an app signs in with Entra ID. Do not invent another one.

The project `CLAUDE.md` or a playbook names the fixed values for the setup. Examples are the session table, the cookie name, the session lifetime, the MSAL scope and prompt, and where the IDs are stored.

## Flow

1. The SPA signs the user in with `@azure/msal-browser` and `@azure/msal-react`.
2. The SPA sends the ID token once to a session endpoint of the API.
3. The API validates the token: signature from the tenant JWKS, issuer `https://login.microsoftonline.com/<tenant>/v2.0`, audience equal to the client ID, and a required `oid` claim.
4. The API creates or updates the user by `oid` and creates a server-side session.
5. The API sets an `HttpOnly`, `Secure`, `SameSite=Strict` session cookie. A session can be revoked.
6. Each later request sends the cookie. The auth middleware looks up the session and puts it on the request state. No Entra call is made per request.

## Rules

- **Config is runtime, not build time.** Tenant ID, client ID, and redirect URI come from a runtime config object. Never read build-time environment values for them. The project `CLAUDE.md` or a playbook says how the config reaches the browser.
- **MSAL cache.** `sessionStorage` is the default cache location. The project `CLAUDE.md` or a playbook names the scope and the prompt.
- **Validate on the server.** The server never trusts a role or an ID from the browser. It reads them from its own session and user row.
- **Every route has an auth dependency.** A public route is a deliberate, reviewed exception.
- **Check ownership, not only login.** Reads and writes filter by the owner or the role of the session user. A user must not reach data of another user.
- **Admin routes** use the admin middleware. If the project has an admin impersonation mode, the check runs after that mode is applied, so an admin in that mode is refused like any user.
- **CORS headers.** The ingress CORS allow-list names each custom request header. Add a new custom header to the list. Without it, preflight fails in deployed environments. The project `CLAUDE.md` or a playbook gives the current list.
- **Do not log** tokens, session ids, or the cookie.

## Configuration

| Value | Where it is set |
| --- | --- |
| Entra tenant ID and client ID (MSAL app registration) | The project `CLAUDE.md` or a playbook names the store for each value. |
| Redirect URI | Registered in the Entra app registration for each URL (local and every environment). Set in the local env file for local runs. |
| Session lifetime | An API setting. The project `CLAUDE.md` or a playbook gives the default. |

## Tests

- Backend tests stub the session retriever and send the session cookie. The test client does not sign in for you. See the project testing rules.
- Frontend tests wrap components in the session provider with a fake session.
- The real sign-in cannot run in an automated session. A browser test suite can reuse a saved session.

## Changing a port locally

The redirect URI includes the port. Register the new URI in Entra before you move the web port. See the `workflow:devops` agent.
