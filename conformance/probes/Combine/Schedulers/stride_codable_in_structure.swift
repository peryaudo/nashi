// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride:Encodable, ImmediateScheduler.SchedulerTimeType.Stride:Decodable, ImmediateScheduler.SchedulerTimeType.Stride.encode(to:), ImmediateScheduler.SchedulerTimeType.Stride.init(from:): a structure of the probe that holds a stride is encoded and decoded with its stride.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Schedulers_stride_codable_in_structure(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    func text<T: Encodable>(_ value: T) -> String {
        guard let data = try? encoder.encode(value) else { return "<did not encode>" }
        return String(decoding: data, as: UTF8.self)
    }
    struct Holder: Codable {
        var delay: Stride
        var name: String
    }
    let encoded = text(Holder(delay: Stride(6), name: "h"))
    r.record("text", encoded)
    let back = try? JSONDecoder().decode(Holder.self, from: Data(encoded.utf8))
    r.record("decodes", back != nil)
    r.record("magnitude", back?.delay.magnitude ?? 0)
}
