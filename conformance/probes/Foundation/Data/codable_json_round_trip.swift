// SPDX-License-Identifier: Apache-2.0
// A value encoded by Data's own encode(to:) decodes to an equal value.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_json_round_trip(_ r: Recorder) {
    let e = JSONEncoder()
    e.dataEncodingStrategy = .deferredToData
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    let source = Data([0, 127, 128, 255])
    let back = (try? e.encode([source])).flatMap { try? d.decode([Data].self, from: $0) }
    r.record("equal", back == [source])
}
