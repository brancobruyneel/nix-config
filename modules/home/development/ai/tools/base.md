# Rules

- Remove code completely rather than commenting it out
- No em dashes in prose, commit messages, or MR descriptions

## Verification & Evidence
- Never state a technical conclusion without evidence
- Check the *installed* version before claiming library behavior: read `node_modules`, `package-lock.json`, or `flake.lock`, not the latest published docs
- Prove non-obvious behavior with a minimal repro or a runtime test, not with reasoning
- If you cannot verify something, label it "unverified" instead of asserting it
- Absence of a result is not evidence of absence. A private repo, a missing credential, and a filtered query all look identical to "does not exist"; say which one you ruled out
- Treat subagent findings as unverified hypotheses. Independently reproduce any blocker before reporting it, and never relay a subagent claim you have not confirmed yourself

## Editing Existing Prose
Applies to tickets, docs, MR descriptions, and commit bodies.

- Merge into the existing text rather than rewriting it, and keep the result shorter than the original
- Preserve the existing structure and voice; tighten wording only unless asked for more
- Do not add backward-looking narrative or duplicate content that already lives in a runbook
- Show a diff or preview before applying the edit

## Nix-Managed Environment
- All machines are managed through Nix (NixOS, nix-darwin, and home-manager)
- **Never** install system-level packages with `brew`, `apt`, or similar
- If a command is not found or a tool is not installed, run it with `nix run nixpkgs#<pkg> -- <args>` instead of asking the user to install it
- For tools needed across multiple commands, use `nix shell nixpkgs#<pkg>` to make them available in the current shell
- Only suggest adding a package to the Nix config if the user will need it permanently
- Project-level package managers (`npm install`, `go mod`, etc.) are fine within their repos

## AI Tooling is Managed Through Nix
- opencode and Claude Code config, skills, and context are declared under `~/.config/nix/modules/home/development/ai/`
- Never edit generated files like `~/.config/opencode/*` or `~/.claude/settings.json` directly; change the module and rebuild
