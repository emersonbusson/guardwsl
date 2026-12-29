.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/process/submitting-patches.rst

==================
Submitting patches
==================

Start from the current public main branch and open a topic pull request.
Write an English summary, include the tests you actually ran and give an
observable condition for reverting the change. Preserve history and tags.

Run the source checks from the repository root::

    cargo fmt --all -- --check
    cargo clippy --locked --all-targets -- -D warnings
    cargo test --locked -- --test-threads=1

Two process-inspection tests require non-interactive read-only inspection
through sudo. Run ``cargo test --locked -- --ignored --test-threads=1``
only on an appropriate isolated runner. Keep the test process unprivileged.

For cleanup changes, use a temporary fixture with a protected sibling.
Test an eligible path, a near match, a busy path and a change between
planning and execution. Check dry-run accounting, audit order and the
second pass. For monitor changes, exercise an overdue routine timer,
persistent pressure and a failed probe.

Build the manual with Sphinx from the repository root::

    sphinx-build -C -W -b html Documentation /tmp/guardwsl-manual
