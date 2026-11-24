// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_japanese_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .japanese)
    r.record("same", cal.identifier == .japanese)
    r.record("equalsOther", cal.identifier == .gregorian)
}
