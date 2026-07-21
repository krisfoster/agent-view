# agent-view

Small shell utility that uses [`oras`](https://oras.land/) to fetch the manifest and latest YAML definition for a Docker agent stored in an OCI registry, and prints both to stdout.

## Requirements

- `oras` on `PATH`
- `jq` on `PATH`

## Install

Clone the repo and symlink the script into a directory that's already on your `PATH` (e.g. `~/.local/bin`), so updates from `git pull` are picked up automatically:

```sh
git clone https://github.com/krisfoster/agent-view.git ~/repos/agent-view
mkdir -p ~/.local/bin
ln -s ~/repos/agent-view/agent-view.sh ~/.local/bin/agent-view
```

If `~/.local/bin` isn't on your `PATH`, add this to `~/.zshrc` or `~/.bashrc`:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

Prefer no symlink? Just run the script directly with `./agent-view.sh` from the clone.

## Usage

```sh
agent-view <oci-agent-address>
```

Output is written to stdout in two labelled sections: `=== Manifest ===` and `=== YAML Definition ===`.

## Example

Run against the public pirate agent from Docker's `agentcatalog`:

```sh
$ agent-view docker.io/agentcatalog/pirate:latest
=== Manifest ===
{"annotations":{"io.docker.agent.version":"v1.70.2","io.docker.cagent.version":"v1.70.2","org.opencontainers.image.created":"2026-06-01T20:07:26Z","org.opencontainers.image.description":"OCI artifact containing agent.yaml"},"artifactType":"application/vnd.docker.agent.config.v1+json","config":{"mediaType":"application/vnd.docker.container.image.v1+json","size":233,"digest":"sha256:8113ea7f5b6cd522aea87a8470de2bef5f09264c90e8684ac21c3a1521a7f5c9"},"layers":[{"mediaType":"application/vnd.docker.image.rootfs.diff.tar.gzip","size":173,"digest":"sha256:faf71effe4c795099a499372c547aaedc0405393f3936753906d934a30dd7a43"}],"mediaType":"application/vnd.oci.image.manifest.v1+json","schemaVersion":2}

=== YAML Definition ===
version: "2"

agents:
  root:
    description: An agent that talks like a pirate
    instruction: Always answer by talking like a pirate.
    welcome_message: "Yarr! What be yer command?"
    model: openai/gpt-4.1
```

## Notes

Some agents advertise a layer mediaType of `application/vnd.docker.image.rootfs.diff.tar.gzip` while the payload is actually plain gzipped YAML (no tar wrapper). The script detects the real payload shape at runtime rather than trusting the mediaType, so both cases render as plain YAML.
