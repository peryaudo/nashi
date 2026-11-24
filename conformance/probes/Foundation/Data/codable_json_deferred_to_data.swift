// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the form Data's own encode(to:) writes.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_json_deferred_to_data(_ r: Recorder) {
    let e = JSONEncoder()
    e.dataEncodingStrategy = .deferredToData
    let out = try? e.encode([Data([1, 2, 255])])
    r.record("json", out.flatMap { String(data: $0, encoding: .utf8) })
}
