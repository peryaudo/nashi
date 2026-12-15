<!-- SPDX-License-Identifier: Apache-2.0 -->
# Withheld worker text, version 1

Before withholding an open point, the flow asks an author who names a holdout probe in an open
point to answer by area once. If the next answer still names a holdout probe in an open point,
the flow stores the whole point. The accepted answer keeps the other points in order.

The flow also stores an implementer's probe finding or reason for raising a finding again when it
names a holdout probe. It stores a probe author's answer to a holdout review finding under the same
rule. The shared exchange and log use a fixed sentence naming the affected areas. An implementer's
matching unmet ends the run with an area-safe diagnostic. A matching unmet in a probe author's
holdout review answer retains the unmet outcome with the area sentence. Coverage validation runs
before an answer's open points can be withheld. Failure to store the withheld text ends the run.
Other shared probe-author answers still trigger refusal when their fields name a holdout probe.
The usual dispute rule applies after the probe author receives a withheld reason.

The root checkout's `conformance/goldens/_holdout/.open-points/<slug>.json`
holds an ordered JSON array of unique strings. Each open point starts with the role followed by a
colon and newline, then the point as returned by the author. The flow adds those entries to later
probe-author and reviewer tasks. An entry starting with `Probe author only: ` has a label followed
by a colon and newline, then the withheld worker text. The flow sends those entries on standard
input only to the probe author and suppresses diagnostics from those steps that could echo the
task. Numbered author tasks map current finding numbers to the labels of withheld implementer
findings. Withheld open points still reach both roles, including points reported in holdout review
answers. An absent file means there are no entries. Keeping the file in the root checkout lets it
survive parking the worktree. The item command excludes the directory from Git and removes any old
file for the slug when it creates a new branch.
