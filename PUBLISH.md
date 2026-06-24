# Publishing

The local repository is ready to publish.

## 1. Re-authenticate GitHub CLI

```powershell
gh auth login -h github.com
```

Recommended choices:

- GitHub.com
- HTTPS
- Authenticate with browser

Then verify:

```powershell
gh auth status
```

## 2. Create and push the public repository

From this folder:

```powershell
gh repo create MiroFish-skills --public --description "Portable MiroFish-style multi-agent prediction skill package for Codex, Claude Code, OpenClaw, and Hermes" --source . --remote origin --push
```

If the repository already exists:

```powershell
git remote add origin https://github.com/<your-username>/MiroFish-skills.git
git push -u origin main
```

## 3. Optional GitHub settings

- Add topics: `mirofish`, `multi-agent-simulation`, `forecasting`, `ai-agents`, `skills`, `codex`, `claude-code`, `openclaw`, `hermes`.
- Set social preview image: `mirofish/assets/github-social-preview.png`.
