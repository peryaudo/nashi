// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_indian_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .indian)
    r.record("same", cal.identifier == .indian)
    r.record("equalsOther", cal.identifier == .gregorian)
}
