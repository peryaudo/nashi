// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_property(_ r: Recorder) {
    struct Event: Encodable {
        let name: String
        let start: Date
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(Event(name: "launch", start: Date(timeIntervalSinceReferenceDate: 3600.25)))
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
