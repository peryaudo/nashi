// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_empty_and_simple(_ r: Recorder) {
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("empty", String(data: try! enc.encode(DateComponents()), encoding: .utf8)!)
    r.record("ymd", String(data: try! enc.encode(DateComponents(year: 2024, month: 3, day: 10)), encoding: .utf8)!)
}
