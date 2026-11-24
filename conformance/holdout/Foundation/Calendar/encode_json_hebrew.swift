// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_encode_json_hebrew(_ r: Recorder) {
    var cal = Calendar(identifier: .hebrew)
    cal.timeZone = TimeZone(identifier: "Asia/Jerusalem")!
    cal.locale = Locale(identifier: "he_IL")
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    var text: String? = nil
    do {
        text = String(decoding: try encoder.encode(cal), as: UTF8.self)
    } catch {
        text = "error"
    }
    r.record("json", text)
}
