// SPDX-License-Identifier: Apache-2.0
// A probe written as PROMPT.md §7.1 shows one, without an isolation.
import ProbeKit

func probe_ProbeKitFixture_Table_plain(_ r: Recorder) {
    r.record("values", [1, 2, 3].map { $0 * 2 })
}
