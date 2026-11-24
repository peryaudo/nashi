// SPDX-License-Identifier: Apache-2.0
// A probe that the fixture places in the held-back set.
import ProbeKit

func probe_ProbeKitFixture_Table_held_back(_ r: Recorder) {
    r.clock.schedule(after: 1) { r.record("fired", true) }
    r.clock.advance(by: 1)
}
