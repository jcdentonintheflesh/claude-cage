# Claude Cage

Claude Code in a Docker container that sees one folder, reaches only the hosts you allow, and keeps its own login.

```
$ ./cage test
  runs as                            node
  host home folders visible          0
  ssh keys visible                   0
  system files                       read-only
  api.anthropic.com                  reachable
  example.com                        refused by the proxy
  around the proxy                   no route
  your machine                       no route
```

## Do you still need this?

Claude Code has its own sandbox now. Run `/sandbox` and shell commands can no longer read `~/.ssh`, `~/.aws` and friends. If that is all you want, use it. It needs no Docker.

The built-in sandbox covers shell commands. The file tools, MCP servers and hooks run outside it, and its own docs say it is not a security boundary. A container puts the whole Claude Code process inside the wall. That buys you three things the sandbox does not:

1. **Everything is inside.** File tools, MCP servers and hooks see the one folder you mounted and nothing else, because nothing else exists in there.
2. **A network allowlist that cannot be argued with.** The container has no route to the internet. Its only way out is a proxy that passes the hosts in `proxy/allowlist` and refuses the rest, including your own machine and your local network.
3. **A separate login per profile.** A work account, a client's account and your own can run side by side without seeing each other's sign-in or files.

The third one is the common case: you have a personal Claude account and a seat in a company's or a client's organisation, and you want to keep the two apart.

## Use it

You need Docker Desktop (Mac, Windows) or Docker Engine (Linux), and a Claude subscription. On Windows, run it from WSL.

```bash
git clone https://github.com/jcdentonintheflesh/claude-cage.git
cd claude-cage
./cage ~/code/my-project
```

The first run builds two small images, then opens Claude Code on that folder. Sign in once and the login stays in a Docker volume.

| Command | What it does |
|---|---|
| `./cage [folder]` | Open Claude on a folder. Default is the current one. |
| `./cage test` | Check the isolation. No sign-in needed. |
| `./cage rebuild` | Rebuild the images, to update Claude Code or after editing `config/` or the allowlist. |
| `./cage reset` | Forget this profile's sign-in. |

It refuses to mount your home folder or the disk root.

## Two accounts

```bash
CAGE_PROFILE=client ./cage ~/code/client-project
```

Each profile gets its own volume, network and containers. `client` never sees the default profile's login, and the two can run at the same time.

## What is inside

| | |
|---|---|
| User | `node`, not root. All Linux capabilities dropped, no privilege escalation. |
| Filesystem | Read-only, except the folder you mounted, the login volume and `/tmp`. |
| Network | None, except through the allowlist proxy. HTTPS only. |
| Limits | 4 GB of memory, 512 processes. |
| npm | Refuses packages published in the last 7 days. |
| Rules | `config/CLAUDE.md` and `config/settings.json` are copied in on every start. |

## The allowlist

`proxy/allowlist` is one regular expression per line. It ships with Anthropic and Claude, GitHub over HTTPS, npm and PyPI. Add what your project needs and run `./cage rebuild`.

Git over SSH does not work in the cage, on purpose: there are no keys in there. Use HTTPS remotes.

## Limits

- Claude can do anything it likes to the folder you mount. Mount a project, keep it in git.
- The login volume is readable by whatever runs inside the container. That is true of any container that holds a sign-in.
- Docker on Mac and Windows runs containers in a VM. On Linux the container shares your kernel, which is a weaker wall.
- The allowlist filters by host name. A host you allow can still be used to send data out.

## License

[MIT](LICENSE)

Built by [@vxdenton](https://x.com/vxdenton)
