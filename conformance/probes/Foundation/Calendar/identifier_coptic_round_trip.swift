// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_coptic_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .coptic)
    r.record("same", cal.identifier == .coptic)
    r.record("equalsOther", cal.identifier == .gregorian)
}
