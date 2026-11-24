// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_ethiopicAmeteAlem_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .ethiopicAmeteAlem)
    r.record("same", cal.identifier == .ethiopicAmeteAlem)
    r.record("equalsOther", cal.identifier == .gregorian)
}
