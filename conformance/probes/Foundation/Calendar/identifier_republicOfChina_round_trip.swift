// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_republicOfChina_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .republicOfChina)
    r.record("same", cal.identifier == .republicOfChina)
    r.record("equalsOther", cal.identifier == .gregorian)
}
