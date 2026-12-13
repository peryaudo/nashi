// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_other_fields_sorted(_ r: Recorder) {
    var c = DateComponents(hour: 1, minute: 2, weekday: 6)
    c.isLeapMonth = true
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("json", String(data: try! enc.encode(c), encoding: .utf8)!)
}
