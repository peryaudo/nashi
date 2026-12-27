<!-- SPDX-License-Identifier: Apache-2.0 -->
# Private text check

The commit hook checks the proposed Git index and message. The prelanding
check uses the same rules against each commit in the item after rebase.
A declaration name must match a whole word in an addition or message.
All Swift type declarations count. Other Swift declarations count when their
names contain at least two words and twelve letters. Capitalization changes
and separators distinguish words in compound identifiers. Case matters when
matching a name in text.

A whole-word match anywhere in main's files permits that word. The API
inventory on main is included in that search. Newly added API material can
use the existing ADR-0371 exception in the inventory entry and associated
module documentation when it meets the ADR's requirements. If Swift
declarations cannot be read, the check reports an existing refusal or exits 2.
The existing checks for line runs, quoted text, Japanese text and private
assets also run. Diagnostic paths withhold declaration words only when the
shared-text exception does not apply.

## Declaration reader protocol, version 1

`harness/private_text.py` sends NUL-terminated Swift paths to
`harness/declared_names.swift`. On success the reader emits one UTF-8 row per
distinct declaration name. Each row contains its kind (`type` or `other`), a
tab, the name and a newline. If a name has both kinds, it is a type. The reader
exits 1 without rows when a source is unreadable or unparseable. Neither the
rows nor the contents of the private clone are stored in git. The cache holds
the compiled reader and its build modules.

## History report

`python3 -B harness/private_text.py --audit` checks the declaration rule on
500 first-parent commits of main, using each commit's parent as its baseline.
The report gives the commit, path, line numbers and category for each refusal,
with separate totals for types and other declarations. It omits the protected
probe and golden paths. No matching text is printed.

The audit at main tip `352e9aec4a1c28e4294918f41a8d433a85fbfa68` checked
all 500 commits in this scope and reported zero
refused lines for types and zero for other declarations. The false-refusal
count was therefore zero for both categories. The check includes both
categories.
