<!-- SPDX-License-Identifier: Apache-2.0 -->
# Withheld open points, version 1

Before withholding an open point, the flow asks an author who names a holdout probe in an open
point to answer by area once. If the next answer still names a holdout probe
in an open point, the flow stores the whole point. The accepted answer keeps
the other points in order. A shared answer to a finding still triggers refusal
when its other fields name a holdout probe.

The root checkout's `conformance/goldens/_holdout/.open-points/<slug>.json`
holds an ordered JSON array of unique strings. Each string starts with the role
and a colon and newline, followed by the open point as returned by the author.
An absent file means there are no entries. The flow adds the entries to later
probe-author and reviewer tasks. Keeping the file in the root checkout lets
it survive parking the worktree. The item command excludes the directory from
Git and removes any old file for the slug when it creates a new branch.
