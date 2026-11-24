// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_buddhist_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .buddhist)
    r.record("same", cal.identifier == .buddhist)
    r.record("equalsOther", cal.identifier == .gregorian)
}
