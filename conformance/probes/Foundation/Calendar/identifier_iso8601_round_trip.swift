// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_iso8601_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .iso8601)
    r.record("same", cal.identifier == .iso8601)
    r.record("equalsOther", cal.identifier == .gregorian)
}
