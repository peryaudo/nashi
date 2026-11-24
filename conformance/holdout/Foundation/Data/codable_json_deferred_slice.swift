// SPDX-License-Identifier: Apache-2.0
// The form Data's own encode(to:) writes for a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_json_deferred_slice(_ r: Recorder) {
    let e = JSONEncoder()
    e.dataEncodingStrategy = .deferredToData
    let source = Data([9, 8, 7, 6, 5])
    let out = try? e.encode([source[1..<4]])
    r.record("json", out.flatMap { String(data: $0, encoding: .utf8) })
}
