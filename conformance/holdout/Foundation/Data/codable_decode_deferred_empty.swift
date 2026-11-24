// SPDX-License-Identifier: Apache-2.0
// Data's own init(from:) reads an empty array.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_decode_deferred_empty(_ r: Recorder) {
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    let back = try? d.decode([Data].self, from: Data("[[]]".utf8))
    r.record("counts", back.map { $0.map { $0.count } })
}
