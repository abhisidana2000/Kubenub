# Kubebar

A macOS menu bar app that shows your current Kubernetes context and lets you switch it.

- The menu bar title shows `⎈ <current context>` and picks up switches made elsewhere within 5 seconds.
- The menu lists every context in your kubeconfig; click one to switch.

## Requirements

- macOS with the Xcode command line tools (`swiftc`)
- `kubectl` in `/opt/homebrew/bin`, `/usr/local/bin` or `/usr/bin`

## Build and run

```sh
./build.sh
open Kubebar.app
```

## Self-check

Switches context and back against a copy of your kubeconfig. It refuses to run unless `KUBECONFIG` is set.

```sh
cp ~/.kube/config /tmp/kubeconfig-copy
KUBECONFIG=/tmp/kubeconfig-copy Kubebar.app/Contents/MacOS/Kubebar --self-check
```
