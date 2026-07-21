# agent-view

Small shell utility that uses [`obas`](https://github.com/docker/docker-agent) to fetch the manifest and latest YAML definition for a Docker agent stored in an OCI registry, and prints both to stdout.

## Requirements

- `obas` on `PATH`

## Usage

```sh
./agent-view.sh <oci-agent-address>
```

Example:

```sh
./agent-view.sh docker.io/example/my-agent:latest
```

Output is written to stdout in two labelled sections: `=== Manifest ===` and `=== YAML Definition ===`.
