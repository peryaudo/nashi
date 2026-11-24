// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_property(_ r: Recorder) {
    struct Event: Decodable {
        let name: String
        let start: Date
    }
    let event = try? JSONDecoder().decode(Event.self, from: Data(#"{"name":"launch","start":-10.5}"#.utf8))
    r.record("name", event?.name)
    r.record("start", event?.start.timeIntervalSinceReferenceDate)
}
