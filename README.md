# GuardWSL

**Check disk pressure on WSL2 and native Linux before cleaning build artifacts.**

On WSL2, the free space shown inside Linux can differ from the space left on the Windows volume that stores the distribution. GuardWSL checks that backing volume. On native Linux it checks the filesystem containing the configured scan roots.

## Start here

| Task | Guide |
| --- | --- |
| Build or upgrade the CLI | [Installation and verification](Documentation/admin-guide/install-and-verify.rst) |
| Investigate a full disk | [Operations and recovery](Documentation/admin-guide/operations.rst) |
| Review moved workspaces and Go caches | [Configuration](Documentation/admin-guide/configuration.rst) |
| Integrate structured results | [CLI JSON contract](Documentation/ABI/cli.rst) |
| Understand deletion checks | [Architecture](Documentation/architecture/cleanup-cycle.rst) and [trust model](Documentation/security/trust-model.rst) |
| Submit a change | [Contributor guide](Documentation/process/submitting-patches.rst) |

[Full manual](Documentation/index.rst)

## Terminal walkthrough

[Watch or download the 1080p video · 1 min 28 s](https://github.com/emersonbusson/guardwsl/releases/download/cli-demo-2026-12/guardwsl-1080p.mp4)

Real command output from a WSL2 demonstration session, replayed with English captions. The examples use `jq` to select JSON fields.

| Time | What you will see |
| --- | --- |
| 00:00 | Explore the CLI and check pressure on the backing volume. |
| 00:22 | Validate a separate configuration and inspect retention periods. |
| 00:44 | Read each diagnostic result and review cleanup options. |
| 01:06 | Compare planned and deleted bytes, then inspect recent audit events. |

<details>
<summary>Watch the 22-second preview</summary>

![GuardWSL terminal walkthrough showing diagnostic checks and a cleanup preview](assets/guardwsl.gif)

</details>

## Build and inspect

Use Linux with Rust 1.101.0 and Cargo. From a checkout, build the CLI and inspect the available commands.

```sh
cargo build --locked
./target/debug/guard --version
./target/debug/guard --help
```

## Before removing anything

| Command | What it shows |
| --- | --- |
| `guard status` | Disk pressure and monitor state |
| `guard doctor` | Diagnostic checks, including host visibility |
| `guard config show` | Effective settings and scan roots |
| `guard clean --dry-run` | Candidates for cleanup without removing them |
| `guard history` | Recent audit records |

Use the path to the binary you built if it is outside your PATH. Run as the user who owns the files. Review scan roots, exclusions and the dry run before allowing changes. **Running `guard clean` without `--dry-run` can delete files.**

GuardWSL limits cleanup to recognized regenerable artifacts and rechecks candidates before removal. Keep backups of important files. On WSL2, deleting files inside Linux may leave the virtual disk at its previous size. Measure physical space on the Windows volume separately.

## Read the results

```sh
guard config validate
guard status --json
guard doctor --json
guard clean --dry-run --json
guard history --limit 4 --json
```

A running monitor and a failed boot check can appear together. The monitor reports the current session. Check boot integration separately before relying on automatic startup. A dry run reports its estimate in `cleanup.planned_logical_bytes`. The `cleanup.deleted_logical_bytes` value should stay at zero.

## License

Choose either [MIT](LICENSE-MIT) or [Apache 2.0](LICENSE-APACHE).

## Public releases

The first planned public software release is `v1.0.2`. The demo video has its own tag.
Change the version in `Cargo.toml` and update the matching package in `Cargo.lock` for a new release.
After CI passes on the current tip of `main`, GitHub Actions publishes the
[Linux amd64 archive and SHA256SUMS](https://github.com/emersonbusson/guardwsl/releases).
Download both files into an empty directory and run `sha256sum -c SHA256SUMS`
before extracting the archive. The executable is `guard`.

To retry, run the CI workflow on `main`. An existing release is left intact.
A pushed version tag must match the source version and the current main commit.
