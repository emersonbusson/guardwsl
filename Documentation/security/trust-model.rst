.. SPDX-License-Identifier: MIT OR Apache-2.0
.. Source: https://github.com/emersonbusson/guardwsl
.. File: Documentation/security/trust-model.rst

===================
Cleanup trust model
===================

Run GuardWSL as the data owner. A recognized directory name alone cannot
establish permission to remove it. A project artifact needs its expected
context, a safe owner, Git exclusion and no tracked contents.
Dependency cleanup also requires a recognized lockfile.

Treat symlinks, mount crossings, external hard links, special files and
unreadable process state as separate hazards. The planner does not follow
workspace aliases. Inspection includes open descriptors, process working
directories and mapped files. A later reference can veto a planned action.

A process can change a directory between checks. Keep backups and avoid
operating on writable trees shared with untrusted users. Never disable
a protection just to make a preview show more candidates.

Before reporting a problem, redact personal paths, account identifiers
and command lines. Supply the revision, platform, expected outcome
and a minimal synthetic reproduction. Keep sensitive disclosures private.
