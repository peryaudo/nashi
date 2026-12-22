# SPDX-License-Identifier: Apache-2.0
"""The limit that only stops a hung test, in seconds (harness/tests/test_hang_limits.py).

A test takes it for every subprocess, wait, join and polling loop whose running out it neither
provokes nor measures, so that a slow machine fails none of them.
"""

HANG_LIMIT = 900
