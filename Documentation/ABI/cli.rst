.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/ABI/cli.rst

=================
CLI JSON contract
=================

Ignore unknown object fields. Require a known outcome before treating an
action as complete.

``status``
    ``cleanup_policy.allowlist`` contains the stable category names.
    ``cleanup_policy.follow_links`` is false. ``monitor.next_maintenance_at``
    is an estimated UTC deadline or null when scheduling is unavailable.
    A missing monitor can also leave the entire monitor value null.

``clean --dry-run``
    ``cleanup.planned_logical_bytes`` is an estimate.
    ``cleanup.deleted_logical_bytes`` stays zero. Inspect
    ``cleanup.planning_skips`` for exclusions and coverage.

``clean``
    Actions distinguish ``removed``, ``skipped`` and ``failed``.
    ``host_free_delta_bytes`` can be negative or null. Other applications
    can write during the same interval.

JavaScript cache action
=======================

New results serialize ``javascript_cache``. GuardWSL also accepts
``java_script_cache`` in older saved results. This example is an action
inside ``cleanup.actions``. Its path and size are synthetic.

.. literalinclude:: fixtures/javascript-cache.json
   :language: json
