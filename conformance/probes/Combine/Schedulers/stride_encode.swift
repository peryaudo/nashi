// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the JSON text of Stride(5) and of [Stride(5), Stride(-2)] (memo item S14).
import Combine
import Foundation
import ProbeKit

func probe_Combine_Schedulers_stride_encode(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    func text<T: Encodable>(_ value: T) -> String {
        guard let data = try? encoder.encode(value) else { return "<did not encode>" }
        return String(decoding: data, as: UTF8.self)
    }
    r.record("single", text(Stride(5)))
    r.record("array", text([Stride(5), Stride(-2)]))
}
