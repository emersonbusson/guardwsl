.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/admin-guide/configuration.rst

==========================
Configuration and coverage
==========================

The usual path is ``/home/example/.config/guardwsl/config.toml``. A custom
``XDG_CONFIG_HOME`` changes the base directory. Keep mode ``0600``,
run ``guard config validate`` and inspect ``guard config show``.
Unknown settings cause validation to fail.

Choose a scope
==============

Edit the existing ``[cleanup]`` table. Keep your protected paths. Replace
the examples with absolute paths owned by the service account::

    [cleanup]
    scan_roots = ["/home/example/projects", "/mnt/e/projects/repo"]
    go_build_caches = ["/tmp/example-build/go-build"]

Repository discovery is bounded to four levels. A direct workspace
symlink can appear in the dry run's planning skips. Use the real project
directory as a separate root after reviewing its owner, mode and exclusions.
Windows drives can have different permission semantics. Avoid broad roots
on shared volumes. A protection tied to an old path may need an
equivalent entry for the new location.

Additional Go compiler caches
==============================

``go_build_caches`` defaults to an empty list and accepts up to 32 distinct
absolute paths ending in ``go-build``. Assign a dedicated, private parent.
Check ``go env GOCACHE`` in the actual build environment.

GuardWSL checks the Go README marker, hexadecimal bucket names and matching
artifact names. A foreign file, unexpected link or repository boundary
prevents removal. The monitor does not recursively claim temporary trees.
Remove the entry when its owner retires the build.

Retention and timing
====================

Defaults are seven days for caches and builds and thirty days for
dependencies. Under pressure the critical age can shorten these periods.
``--all-caches`` includes recent allowlisted caches while retaining build
and dependency age checks. Preview with ``guard clean --dry-run --json``.

The default poll is 30 seconds and routine maintenance runs every six
hours. Under pressure, the cooldown is 120 seconds, falling to 60 seconds
at critical and 30 seconds at emergency. A healthy volume below its target
uses 15 minutes. A busy lock or failed probe can defer a pass.
