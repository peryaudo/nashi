// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_kannada_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .kannada)
    r.record("same", cal.identifier == .kannada)
    r.record("equalsOther", cal.identifier == .gregorian)
}
