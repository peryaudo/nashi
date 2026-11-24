// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_telugu_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .telugu)
    r.record("same", cal.identifier == .telugu)
    r.record("equalsOther", cal.identifier == .gregorian)
}
