# k9slnav

View and merge Kubernetes pod logs in [lnav](https://lnav.org) across multiple
kube-contexts via a custom `kubectl://` URL scheme, with [k9s](https://k9scli.io)
plugins to open logs at pod-, workload- or container-level.

Based on [shoffmeister/lnav-formats](https://github.com/shoffmeister/lnav-formats),
reworked for multiple contexts and for launching from k9s.

Requires lnav **0.12.0+** (url-scheme handlers) and `kubectl` on `PATH`.

## Install

```bash
./install.sh        # installs formats + handler + config into ~/.config/lnav, then validates
```

For k9s, merge `k9s/plugins.yaml` into `~/.config/k9s/plugins.yaml` (picked up on next start).

## URL scheme

```
kubectl://<context>/<namespace>/<resource-type>/<resource-id>[?params]
oc://<context>/<namespace>/<resource-type>/<resource-id>[?params]
```

Builds `kubectl --context=<ctx> logs --namespace=<ns> [flags] <type>/<id>`.
`resource-type/resource-id` is anything `kubectl logs` accepts: `pod/<name>`,
`deployment/<name>`, `statefulset/<name>`, …

### Parameters

| param              | default | meaning                                            |
|--------------------|---------|----------------------------------------------------|
| `follow`           | `true`  | `--follow`; `follow=false` = one-shot dump and exit |
| `tail`             | `2000`  | `--tail=N`                                          |
| `since`            | —       | `--since=<dur>`, e.g. `since=1h`                    |
| `container`        | —       | `--container=<name>` (a single container)          |
| `all-containers`   | `true`  | `--all-containers`; `all-containers=false` disables |
| `previous`         | —       | `previous=true` → `--previous`                     |
| `timestamps`       | —       | `timestamps=true` → `--timestamps`                 |
| `max-log-requests` | —       | `--max-log-requests=N`                             |

Multiple params are joined with `&`; quote the URL in a shell.

### Examples

```bash
# stream a pod
lnav 'kubectl://my-context/my-namespace/pod/my-pod'

# one-shot dump of the last 500 lines
lnav 'kubectl://my-context/my-namespace/pod/my-pod?follow=false&tail=500'

# a single container of a multi-container pod
lnav 'kubectl://my-context/my-namespace/pod/my-pod?container=app'

# a deployment over the last hour
lnav 'kubectl://my-context/my-namespace/deployment/my-deploy?since=1h'

# merge several sources, ordered by time (UTC is kept in sync)
lnav 'kubectl://my-context/my-namespace/pod/pod-a' \
     'kubectl://my-context/my-namespace/pod/pod-b'
```

## k9s

`k9s/plugins.yaml` adds:

- `Ctrl-L` on a pod/deployment/statefulset/… — open its logs in lnav (stream);
- `Shift-L` — same, one-shot dump (`follow=false&tail=5000`);
- `Ctrl-L` on a container row (after drilling into a pod) — stream only that container.

## Log formats

Custom lnav formats are included because the relevant built-ins mis-parse these
(`java_log` swallows stack traces, `bunyan_log` grabs the JSON):

- `formats/springboot.json` — Spring Boot / logback console
  (`<ts> <LEVEL> <pid> --- [thread] [mdc] logger : msg`); multi-line stack traces
  fold into one entry.
- `formats/go-slog.json` — Go `log/slog` JSON (`time`/`level`/`msg` + extra fields).

They deliberately omit an explicit `timestamp-format` so lnav reads `...Z` as UTC,
keeping multi-pod merges time-synced.

## Changes vs upstream

- **context in the URL** (upstream only used the current context);
- positional `ns/type/id` path that maps 1:1 onto k9s variables;
- fixed the `all-containers` flag (upstream forced it always-on);
- switchable `follow` plus `tail`/`since`/`previous`/`container` params.
