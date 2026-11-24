// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_chinese_round_trip(_ r: Recorder) {
    let cal = Calendar(identifier: .chinese)
    r.record("same", cal.identifier == .chinese)
    r.record("equalsOther", cal.identifier == .gregorian)
}
