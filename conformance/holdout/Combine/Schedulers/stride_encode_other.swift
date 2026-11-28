// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the JSON text of Stride(42) and of [Stride(42), Stride(-8)] (memo item S14).
// The public set observes the same behavior with other inputs in stride_encode.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Schedulers_stride_encode_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    func text<T: Encodable>(_ value: T) -> String {
        guard let data = try? encoder.encode(value) else { return "<did not encode>" }
        return String(decoding: data, as: UTF8.self)
    }
    r.record("single", text(Stride(42)))
    r.record("array", text([Stride(42), Stride(-8)]))
}
