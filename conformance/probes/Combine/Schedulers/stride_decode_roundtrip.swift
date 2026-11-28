// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the JSON text of Stride(5) decoded again: magnitude of the result (memo item S14).
import Combine
import Foundation
import ProbeKit

func probe_Combine_Schedulers_stride_decode_roundtrip(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    func text<T: Encodable>(_ value: T) -> String {
        guard let data = try? encoder.encode(value) else { return "<did not encode>" }
        return String(decoding: data, as: UTF8.self)
    }
    let decoder = JSONDecoder()
    let single = try? encoder.encode(Stride(5))
    let array = try? encoder.encode([Stride(5), Stride(-2)])
    let one = single.flatMap { try? decoder.decode(Stride.self, from: $0) }
    let many = array.flatMap { try? decoder.decode([Stride].self, from: $0) }
    r.record("single decodes", one != nil)
    r.record("single magnitude", one?.magnitude ?? 0)
    r.record("array decodes", many != nil)
    r.record("array magnitudes", many?.map { $0.magnitude } ?? [])
}
