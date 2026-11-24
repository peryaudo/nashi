// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_gregorian_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .gregorian)
    r.record("same", cal.identifier == .gregorian)
    r.record("equalsOther", cal.identifier == .iso8601)
}
