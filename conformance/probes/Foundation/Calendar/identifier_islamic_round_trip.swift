// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_islamic_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .islamic)
    r.record("same", cal.identifier == .islamic)
    r.record("equalsOther", cal.identifier == .gregorian)
}
