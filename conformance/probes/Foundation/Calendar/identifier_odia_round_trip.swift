// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_odia_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .odia)
    r.record("same", cal.identifier == .odia)
    r.record("equalsOther", cal.identifier == .gregorian)
}
