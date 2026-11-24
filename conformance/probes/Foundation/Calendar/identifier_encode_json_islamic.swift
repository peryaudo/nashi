// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_encode_json_islamic(_ r: Recorder) {
    let ids: [Calendar.Identifier] = [.islamic, .islamicCivil, .islamicTabular, .islamicUmmAlQura]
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
