.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/architecture/cleanup-cycle.rst

=================================
From disk reading to audit record
=================================

1. **Measure.** On WSL2 identify the physical Windows volume backing the
   distribution. On native Linux measure the filesystem of the scan roots.
2. **Classify.** Apply configured thresholds and volume-relative caps.
   Pressure and the free-space target determine the next pass.
3. **Discover.** Combine exact cache locations with bounded repository
   discovery. Separate planning skips from eligible candidates.
4. **Revalidate.** Check path, filesystem, ownership, age, Git state where
   applicable, process references and current identity.
5. **Record and execute.** A dry run stops at a plan. Execution writes audit
   intent and checks active references again before a same-mount quarantine
   rename. Record the outcome separately.
6. **Observe.** Compare logical bytes with the next host reading. Report
   maintenance at the next eligible poll. Under pressure, an expired
   routine timer cannot stand in for the pressure cooldown.

With a 30-second poll and a 120-second pressure cooldown, a pass completed
at 10:00 predicts another opportunity around 10:02. A heartbeat at 10:00:30
should still point ahead. Probe latency can move the actual start.
