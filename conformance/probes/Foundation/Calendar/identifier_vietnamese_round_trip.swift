// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_vietnamese_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .vietnamese)
    r.record("same", cal.identifier == .vietnamese)
    r.record("equalsOther", cal.identifier == .gregorian)
}
