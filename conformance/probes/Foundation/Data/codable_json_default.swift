// SPDX-License-Identifier: Apache-2.0
// Interaction: JSONEncoder with its default strategy for Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_json_default(_ r: Recorder) {
    let e = JSONEncoder()
    let out = try? e.encode([Data([1, 2, 3])])
    r.record("json", out.flatMap { String(data: $0, encoding: .utf8) })
}
