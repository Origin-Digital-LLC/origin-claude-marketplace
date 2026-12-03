# Pattern: sign-in with MSAL and Entra ID

The browser signs in with Microsoft Entra ID through MSAL. The API checks the ID token once, then uses its own server session. Use this pattern when an app signs in with Entra ID. Do not invent another one.

## Flow

1. The SPA signs the user in with `@azure/msal-browser` and `@azure/msal-react`.
2. The SPA sends the ID token to `POST /api/auth/session`.
3. The API validates the token: signature from the tenant JWKS, issuer `https://login.microsoftonline.com/<tenant>/v2.0`, audience equal to the client ID, and a required `oid` claim.
4. The API creates or updates the user by `oid` and creates a row in the `sessions` table.
5. The API sets an `HttpOnly`, `Secure`, `SameSite=Strict` cookie `session_id`. The default time to live is 1 day. A session can be revoked.
6. Each later request sends the cookie. The auth middleware looks up the session and puts it on the request state. No Entra call is made per request.

## Rules

- **Config is runtime, not build time.** Tenant ID, client ID, and redirect URI come from a runtime config object that the container writes at start. Never read build-time environment values for them.
- **MSAL uses `sessionStorage`** for its cache. Scope is `user.read`. Prompt is `select_account`.
- **Validate on the server.** The server never trusts a role or an ID from the browser. It reads them from its own session and user row.
- **Every route has an auth dependency.** A public route is a deliberate, reviewed exception.
- **Check ownership, not only login.** Reads and writes filter by the owner or the role of the session user. A user must not reach data of another user.
- **Admin routes** use the admin middleware. The check runs after "view as user" mode is applied, so an admin in that mode is refused like any user.
- **The ingress CORS list** allows only the `Authorization`, `Content-Type`, and `X-Requested-With` headers. A new custom header fails preflight in deployed environments.
- **Do not log** tokens, session ids, or the cookie.

## Configuration

| Value | Where it is set |
| --- | --- |
| Entra tenant ID and client ID (MSAL app registration) | GitHub Environment: tenant as a variable, client ID as a secret. Then Key Vault and Container App env vars. |
| Redirect URI | Registered in the Entra app registration for each URL (local and every environment). Set in the local env file for local runs. |
| Session lifetime | An API setting for the session time to live in days |

## Tests

- Backend tests stub the session retriever and send a `session_id` cookie. The test client does not sign in for you. See the project testing rules.
- Frontend tests wrap components in the session provider with a fake session.
- The real sign-in cannot run in an automated session. A browser test suite can reuse a saved session.

## Changing a port locally

The redirect URI includes the port. Register the new URI in Entra before you move the web port. See the `workflow:devops` agent.
