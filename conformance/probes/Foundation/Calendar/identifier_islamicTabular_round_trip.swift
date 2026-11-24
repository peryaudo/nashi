// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_islamicTabular_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .islamicTabular)
    r.record("same", cal.identifier == .islamicTabular)
    r.record("equalsOther", cal.identifier == .gregorian)
}
