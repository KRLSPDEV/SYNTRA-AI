# SYNTRA AI

**An intelligent companion interface for Roblox experiences.**

SYNTRA is an in-game assistant built with Luau and a separate Node.js backend. The Roblox client never receives an AI provider key.

## Current milestones

### 1. Roblox interface
- Futuristic dark interface with purple and cyan accents
- Floating open/close assistant button
- Chat panel with message history and text input
- Responsive sizing for desktop, tablet, and mobile

### 2. SYNTRA AI Brain
- Roblox server sends requests to a trusted HTTPS backend
- Backend calls the OpenAI Chat Completions API
- Short, temporary conversation context per Roblox user
- Backend and per-player rate limits
- Request validation, bounded history, timeouts, and safe error messages
- AI responses are filtered for the receiving player before display

## Repository layout

| Repository file | Purpose / Roblox destination |
|---|---|
| `src/StarterPlayer/SYNTRAClient.client.lua` | LocalScript in StarterPlayer > StarterPlayerScripts |
| `src/ServerScriptService/SYNTRAServer.server.lua` | Script in ServerScriptService |
| `backend/server.mjs` | Node.js HTTPS backend application |
| `backend/package.json` | Backend dependencies and start command |
| `backend/.env.example` | Environment variable template (no real secrets) |

## Setup: deploy the backend

1. Deploy the `backend` folder to a Node.js hosting provider that supports HTTPS and Node.js 20 or newer.
2. Set the service's working directory to `backend` if the host supports monorepos.
3. Configure these environment variables in the host dashboard:
   - `OPENAI_API_KEY`: your provider API key.
   - `SYNTRA_GATEWAY_TOKEN`: a long, random private token.
   - `OPENAI_MODEL`: optional; defaults to `gpt-4o-mini`.
4. Use `npm install` to install dependencies and `npm start` to launch the service.
5. Confirm the public HTTPS address plus `/health` returns a JSON status response.
6. Keep the provider key and gateway token in the host's secret/environment settings. Never commit a real `.env` file.

## Setup: Roblox Studio

1. Add the client LocalScript and server Script to the exact destinations in the table above.
2. In **Game Settings > Security**, enable **Allow HTTP Requests**.
3. In Roblox Creator Dashboard's experience secret settings, create a secret named `SYNTRA_BACKEND_TOKEN`. Its value must exactly match the backend's `SYNTRA_GATEWAY_TOKEN`.
4. In `SYNTRAServer.server.lua`, replace `https://YOUR-BACKEND-HOST/chat` with your deployed HTTPS endpoint ending in `/chat`.
5. Publish the experience and test in a published server. Keep the gateway token private.

## Important security notes

- Never put an AI provider key or gateway token in a LocalScript, ReplicatedStorage, or other client-visible asset.
- The Roblox server uses a Roblox Secret for the backend gateway token.
- The backend accepts requests only with the gateway token and validates message size and user ID.
- Conversation context is temporary, stored in backend memory, limited to the latest eight messages, and expires after 30 minutes. It is cleared when the backend restarts.
- The backend has a per-IP rate limit; the Roblox server also limits each player.
- Responses are filtered for the receiving player. Do not broadcast AI replies to other players without applying the appropriate Roblox text filtering for each recipient.
- Do not execute AI output as Luau or treat it as trusted game commands.

## Test checklist

- [ ] Backend `/health` responds with status `ok`.
- [ ] Backend environment variables are configured on the host.
- [ ] Roblox HTTP requests are enabled.
- [ ] Roblox secret `SYNTRA_BACKEND_TOKEN` matches the backend token.
- [ ] Server script contains the deployed HTTPS `/chat` URL.
- [ ] Test chat in a published Roblox experience.

**Status:** Code is committed and ready for configuration and Studio testing. The live AI connection is not active until a backend is deployed, provider credentials are configured, and the Roblox secret and endpoint are set.
