// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_gujarati_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .gujarati)
    r.record("same", cal.identifier == .gujarati)
    r.record("equalsOther", cal.identifier == .gregorian)
}
