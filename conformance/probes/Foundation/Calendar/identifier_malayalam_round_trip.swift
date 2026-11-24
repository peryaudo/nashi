// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_malayalam_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .malayalam)
    r.record("same", cal.identifier == .malayalam)
    r.record("equalsOther", cal.identifier == .gregorian)
}
