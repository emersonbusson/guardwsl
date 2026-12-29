.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/admin-guide/install-and-verify.rst

========================
Build and verify the CLI
========================

Use a Linux or WSL2 shell as the account that owns the workspace.
Install the Rust toolchain pinned in ``rust-toolchain.toml``.
From a clean checkout, run::

    git status --short
    cargo test --locked -- --test-threads=1
    cargo build --release --locked
    git rev-parse HEAD
    ./target/release/guard --version

The full commit should match HEAD. A source archive without Git metadata
may report ``unknown``. The version number alone cannot identify a fix.

First installation
==================

For manual use, confirm that the destination is unused::

    mkdir -p "$HOME/.local/bin"
    test ! -e "$HOME/.local/bin/guard" && test ! -L "$HOME/.local/bin/guard" &&
        install -m 0755 target/release/guard "$HOME/.local/bin/guard"
    "$HOME/.local/bin/guard" config show

Use ``guard config init`` to write a new configuration when there is
none. Check its roots and exclusions before running cleanup. A standalone
binary does not install a user service. A missing monitor or boot check
can therefore produce a nonzero diagnostic status on a manual install.

Existing installations
======================

Compare the candidate and running installation before switching::

    command -v guard
    guard --version
    ./target/release/guard config validate
    systemctl --user show guardwsl.service -p ExecStart -p MainPID

If validation fails, retain the running binary and its settings. Additional
fields may belong to a different build. Back up the executable, configuration
and unit together. After restarting, compare the live process path, commit,
diagnostics and two successive heartbeats. Restore the matched backup if
any check fails.
