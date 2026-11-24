// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_tamil_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .tamil)
    r.record("same", cal.identifier == .tamil)
    r.record("equalsOther", cal.identifier == .gregorian)
}
