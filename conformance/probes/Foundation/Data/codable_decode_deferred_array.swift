// SPDX-License-Identifier: Apache-2.0
// Data's own init(from:) reads an array of numbers.
import Foundation
import ProbeKit

func probe_Foundation_Data_codable_decode_deferred_array(_ r: Recorder) {
    let d = JSONDecoder()
    d.dataDecodingStrategy = .deferredToData
    let back = try? d.decode([Data].self, from: Data("[[104,105]]".utf8))
    r.record("bytes", back.map { $0.map { Array($0) } })
}
