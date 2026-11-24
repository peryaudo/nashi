// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_persian_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .persian)
    r.record("same", cal.identifier == .persian)
    r.record("equalsOther", cal.identifier == .gregorian)
}
