// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_hebrew_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .hebrew)
    r.record("same", cal.identifier == .hebrew)
    r.record("equalsOther", cal.identifier == .gregorian)
}
