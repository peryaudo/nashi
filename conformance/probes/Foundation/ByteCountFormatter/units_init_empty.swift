// SPDX-License-Identifier: Apache-2.0
// init() and the empty array literal of Units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_units_init_empty(_ r: Recorder) {
    let made = ByteCountFormatter.Units()
    let literal: ByteCountFormatter.Units = []
    r.record("made", made.rawValue)
    r.record("equal", made == literal)
    r.record("isEmpty", made.isEmpty)
}
