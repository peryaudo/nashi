// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vikram_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .vikram)
    r.record("same", cal.identifier == .vikram)
    r.record("equalsOther", cal.identifier == .gregorian)
}
