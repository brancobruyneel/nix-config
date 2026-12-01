{
  config,
  lib,
  ...
}:
let
  cfg = config.custom.ai.claude-code;

  allow = [
    "Grep"
    "Read"
    "Agent"
    "TaskCreate"
    "TaskUpdate"
    "TaskList"
    "TaskGet"

    "Bash(git status:*)"
    "Bash(git log:*)"
    "Bash(git diff:*)"
    "Bash(git show:*)"
    "Bash(git branch:*)"
    "Bash(git remote:*)"

    "Bash(ls:*)"
    "Bash(find:*)"
    "Bash(cat:*)"
    "Bash(head:*)"
    "Bash(tail:*)"

    "Bash(nix eval:*)"
    "Bash(nix flake show:*)"
    "Bash(nix flake metadata:*)"
    "Bash(nix path-info:*)"

    "WebFetch(domain:github.com)"
    "WebFetch(domain:raw.githubusercontent.com)"

    "Edit"

    "Bash(git add:*)"
    "Bash(git commit:*)"
    "Bash(git worktree:*)"
    "Bash(git fetch:*)"

    "Bash(nix build:*)"
    "Bash(nix flake check:*)"
    "Bash(nix flake lock:*)"
    "Bash(nix flake update:*)"
    "Bash(nix search:*)"

    "Bash(workmux:*)"

    "Bash(mkdir:*)"
    "Bash(chmod:*)"
    "Bash(wc:*)"
    "Bash(zip:*)"
    "Bash(unzip:*)"

    "Bash(rg:*)"
    "Bash(grep:*)"

    "Bash(go build:*)"
    "Bash(go vet:*)"
    "Bash(go test:*)"
    "Bash(go mod tidy:*)"
    "Bash(gofmt -l:*)"
    "Bash(npm test:*)"
    "Bash(npm run lint:*)"

    "Bash(systemctl list-units:*)"
    "Bash(systemctl list-timers:*)"
    "Bash(systemctl status:*)"
    "Bash(journalctl:*)"
    "Bash(dmesg:*)"
    "Bash(claude --version)"

    "Bash(gh auth status:*)"
    "Bash(gh browse:*)"
    "Bash(gh issue list:*)"
    "Bash(gh issue view:*)"
    "Bash(gh issue status:*)"
    "Bash(gh pr list:*)"
    "Bash(gh pr view:*)"
    "Bash(gh pr diff:*)"
    "Bash(gh pr status:*)"
    "Bash(gh pr checks:*)"
    "Bash(gh repo view:*)"
    "Bash(gh repo list:*)"
    "Bash(gh release list:*)"
    "Bash(gh release view:*)"
    "Bash(gh run list:*)"
    "Bash(gh run view:*)"
    "Bash(gh search:*)"

    "WebSearch"
  ];

  ask = [
    "Bash(git checkout:*)"
    "Bash(git merge:*)"
    "Bash(git pull:*)"
    "Bash(git push:*)"
    "Bash(git rebase:*)"
    "Bash(git reset:*)"
    "Bash(git restore:*)"
    "Bash(git stash:*)"
    "Bash(git switch:*)"

    "Bash(cp:*)"
    "Bash(mv:*)"
    "Bash(rm:*)"

    "Bash(nix develop:*)"
    "Bash(nix-shell:*)"
    "Bash(nix-build:*)"

    "Bash(gh api:*)"
    "Bash(gh issue create:*)"
    "Bash(gh issue close:*)"
    "Bash(gh issue reopen:*)"
    "Bash(gh issue edit:*)"
    "Bash(gh issue delete:*)"
    "Bash(gh issue comment:*)"
    "Bash(gh pr create:*)"
    "Bash(gh pr merge:*)"
    "Bash(gh pr close:*)"
    "Bash(gh pr reopen:*)"
    "Bash(gh pr edit:*)"
    "Bash(gh pr review:*)"
    "Bash(gh pr comment:*)"
    "Bash(gh release create:*)"
    "Bash(gh release delete:*)"
    "Bash(gh repo create:*)"
    "Bash(gh repo delete:*)"
    "Bash(gh repo fork:*)"
    "Bash(gh run rerun:*)"
    "Bash(gh run cancel:*)"

    "Bash(systemctl disable:*)"
    "Bash(systemctl enable:*)"
    "Bash(systemctl mask:*)"
    "Bash(systemctl reload:*)"
    "Bash(systemctl restart:*)"
    "Bash(systemctl start:*)"
    "Bash(systemctl stop:*)"
    "Bash(systemctl unmask:*)"

    "Bash(curl:*)"
    "Bash(ping:*)"
    "Bash(rsync:*)"
    "Bash(scp:*)"
    "Bash(ssh:*)"
    "Bash(wget:*)"

    "Bash(nixos-rebuild:*)"
    "Bash(sudo:*)"

    "Bash(kill:*)"
    "Bash(killall:*)"
    "Bash(pkill:*)"
  ];

  deny = [
    "Bash(rm -rf /)"
    "Bash(dd:*)"
    "Bash(mkfs:*)"

    "Read(.env)"
    "Read(.env.*)"
    "Bash(cat .env*)"
    "Bash(printenv:*)"
    "Read(~/.ssh/id_*)"
    "Read(~/.config/glab-cli/**)"
    "Read(~/.config/gh/hosts.yml)"
    "Read(~/.aws/**)"
    "Read(~/.docker/config.json)"
    "Read(~/.netrc)"
    "Read(~/.npmrc)"
    "Read(~/.local/share/opencode/auth.json)"
    "Read(//run/agenix/**)"
    "Read(//private/var/run/agenix.d/**)"
  ];
in
{
  config = lib.mkIf cfg.enable {
    programs.claude-code.settings.permissions = {
      inherit allow ask deny;

      defaultMode = "auto";
    };
  };
}
