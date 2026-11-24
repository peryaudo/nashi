// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_ethiopicAmeteMihret_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .ethiopicAmeteMihret)
    r.record("same", cal.identifier == .ethiopicAmeteMihret)
    r.record("equalsOther", cal.identifier == .gregorian)
}
