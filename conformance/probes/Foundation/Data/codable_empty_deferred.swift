// SPDX-License-Identifier: Apache-2.0
// Boundary: the form of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_empty_deferred(_ r: Recorder) {
    let e = JSONEncoder()
    e.dataEncodingStrategy = .deferredToData
    let out = try? e.encode([Data()])
    r.record("json", out.flatMap { String(data: $0, encoding: .utf8) })
}
