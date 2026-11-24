// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_islamicCivil_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .islamicCivil)
    r.record("same", cal.identifier == .islamicCivil)
    r.record("equalsOther", cal.identifier == .gregorian)
}
