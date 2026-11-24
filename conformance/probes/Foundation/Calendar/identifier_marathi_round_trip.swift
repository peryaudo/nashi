// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_marathi_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .marathi)
    r.record("same", cal.identifier == .marathi)
    r.record("equalsOther", cal.identifier == .gregorian)
}
