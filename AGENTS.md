# CDP-XA7ES

A browser front panel for the Sony CDP-XA7ES, a 1995 Japanese CD transport. It streams public-domain audio from the Internet Archive, and its signature is a segmented amber peak meter driven by real audio data. It is a portfolio piece: the meter is an instrument, not decoration.

This is the only instructions file. `CLAUDE.md` imports it, because Claude Code ignores `AGENTS.md` when both exist.

## Read only what the task needs

| Task                                              | Read                                                 |
| ------------------------------------------------- | ---------------------------------------------------- |
| Look, layout, controls, tokens, shortcuts         | The matching section of `cdp-xa7es-prompt.md`        |
| Files, routes, audio graph, builds, state machine | `docs/architecture.md`                               |
| New visual direction, or a design review          | `.impeccable.md`                                     |
| Scope or priorities                               | `docs/prd.md`                                        |
| Why something was built this way                  | `docs/changelog.md` (search it; don't read it whole) |

## Open work

This list is the only place that tracks what is pending. Update it in the PR that changes it.

- Phase D: separate play and pause handlers, and rotary drag.
- Phase E: the tray as the loading surface. The track list is a temporary panel below the chassis until then.
- Portfolio screenshot with the meter lit during playback.

## How it is built

SvelteKit with Svelte 5 runes and Tailwind CSS 4. One source, two builds:

- **Deployed** (`npm run build`, Vercel): `src/routes/api/{resolve,search,stream}` proxy archive.org, so the browser may read the audio and the meter is real.
- **Artifact** (`npm run build:artifact`): one HTML file in `build-artifact/`. It has no proxy, so its meter is synthesized. That fallback belongs to this build only.

## The rule that matters most

In the deployed build, never fake the meter. If it is flat, the audio data is blocked by CORS and the fix is in `/api/stream`, not in the CSS. While a track plays, the console prints `[CDP-XA7ES CORS gate] <min> <max> PASS`. Values stuck at `128 128` mean silence.

## Conventions

- Colors in OKLCH, from `src/lib/styles/tokens.css`. Dark only. Amber, never green: green reads as Technics or Pioneer.
- Fonts: `system-ui` stacks for the silkscreen, `DSEG7 Classic` for the large digits, `Share Tech Mono` for the rest of the display.
- File names in kebab-case, components included. Code comments in English.
- Labels printed on the machine (`TRACK`, `PLAY`, `NO DISC`) stay in English. Any other copy is in neutral Spanish.
- The owner is a designer with limited Svelte and server experience. When you change a server route or the audio graph, explain in the PR why the pattern works.

## Things that look like bugs

- Nothing plays until someone presses `POWER`. That click opens the `AudioContext`, as browsers require.
- archive.org sometimes returns `302` or a `500` for a request that works on the next try, mostly from datacenter IPs. The proxy passes it through. Retry before you change code.
- Default tracks disappear from archive.org over time. The queue skips them.

## Done means checked

- `bash scripts/check.sh` passes: format, lint, types, OKLCH colors and both builds. CI runs it on every PR.
- If you touched audio, the CORS gate prints `PASS` with a real track.
- If you touched the faceplate, you compared it at 1440px and 375px.

Vercel deploys `main` to production, so leave merging to a person.
