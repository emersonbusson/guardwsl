.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/admin-guide/operations.rst

=======================
Operations and recovery
=======================

Run diagnostics under the same account and environment as the monitor::

    guard --version
    guard config validate
    guard doctor --json
    guard status --json
    guard clean --dry-run --json
    guard history --limit 10 --json

Read the JSON even on a nonzero exit. A failed host probe leaves physical
measurements unknown. A preview can still identify eligible paths and write
audit records. Confirm zero deleted bytes and inspect every proposed path.

Decide what to do
=================

* **Host still full.** Check the backing volume. Guest free space may
  increase while a virtual disk retains its physical size.
* **Missing repository.** Check canonical paths, permissions, depth and
  planning skips. A relocated workspace can retain stale exclusions.
* **Busy cache.** Wait for the owner to finish. If inspection failed,
  resolve the diagnostic first. Avoid running the cleaner as root.
* **Stale monitor.** Check ``systemctl --user status guardwsl.service``
  and ``journalctl --user -u guardwsl.service -n 50`` on managed systems.
  Compare the process ID and two timestamps at least one poll apart.
* **Interrupted cleanup.** Preserve quarantine directories and audit
  records. Match the planned path and identity to the observed state.
  Treat a pending intent as unresolved. Restore needed data from a verified
  backup and investigate before resuming automated cleanup.

After reviewing a preview, run ``guard clean`` only if all proposed actions
are acceptable. Execution makes a fresh plan. Compare the final audit with
a second preview. A growing build can recreate cache files immediately.

Check a maintenance forecast
============================

Suppose the poll interval is 30 seconds and the pressure cooldown is
120 seconds. A cleanup just finished at 12:00 UTC. With steady pressure
and regular polls, the first eligible poll is near 12:02 UTC. At 12:00:30
the remaining delay is about 90 seconds. An expired routine timer should
leave that pressure forecast intact.

Compare two status samples with the same monitor PID. Check that
``last_cycle_at`` advances and compare ``next_maintenance_at`` with the
new cycle time. Allow for probe time and changing pressure. A forecast
alone cannot establish that a file was removed. Check the audit outcome.
