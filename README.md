# SYNTRA AI

**An intelligent companion interface for Roblox experiences.**

SYNTRA is an in-game assistant project built with Luau. This first milestone establishes a responsive chat interface and a server-mediated request channel.

## Milestone 1: Foundation + GUI

- Futuristic dark interface with purple and cyan accents
- Floating open/close assistant button
- Chat panel with message history and text input
- Responsive sizing for desktop, tablet, and mobile
- Client/server RemoteEvent architecture
- Basic server-side input validation and per-player rate limiting

> **Current status:** The interface and request framework are ready for Studio testing. The AI provider is not connected yet, so the server returns a setup message instead of pretending to generate AI answers.

## Project layout

| Repository file | Roblox Studio destination |
|---|---|
| `src/StarterPlayer/SYNTRAClient.client.lua` | LocalScript in StarterPlayer > StarterPlayerScripts |
| `src/ServerScriptService/SYNTRAServer.server.lua` | Script in ServerScriptService |

The server script creates the `SYNTRARequest` RemoteEvent in ReplicatedStorage automatically.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. Create a **LocalScript** in StarterPlayer > StarterPlayerScripts and paste the client file into it.
3. Create a **Script** in ServerScriptService and paste the server file into it.
4. Press **Play** to test the assistant interface.
5. Send a message. You should receive the backend setup response.

## Security notes

- Never put an AI provider API key in a LocalScript or any client-visible asset.
- Future AI requests should go through a trusted HTTPS backend from the server.
- Keep request limits and input validation enabled.
- Do not execute arbitrary player-supplied Luau code.
- Before showing generated or user-provided text to other players, apply Roblox's text filtering requirements.

## Next milestone

Connect a trusted backend, add filtered/context-aware AI responses, and introduce optional conversation memory with clear user controls.
