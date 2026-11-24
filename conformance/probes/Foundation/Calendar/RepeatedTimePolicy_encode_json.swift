// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_RepeatedTimePolicy_encode_json(_ r: Recorder) {
    let ids: [Calendar.RepeatedTimePolicy] = [.first, .last]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    var text: String? = nil
    do {
        text = String(decoding: try encoder.encode(ids), as: UTF8.self)
    } catch {
        text = "error"
    }
    r.record("json", text)
}
