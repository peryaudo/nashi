// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_dangi_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .dangi)
    r.record("same", cal.identifier == .dangi)
    r.record("equalsOther", cal.identifier == .gregorian)
}
