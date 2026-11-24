// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_islamicUmmAlQura_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .islamicUmmAlQura)
    r.record("same", cal.identifier == .islamicUmmAlQura)
    r.record("equalsOther", cal.identifier == .gregorian)
}
