// SPDX-License-Identifier: Apache-2.0
// Spec memo Q1 / R9.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_coding_alternate_input(_ r: Recorder) {
    typealias Time = OperationQueue.SchedulerTimeType
    let time = Time(Date(timeIntervalSinceReferenceDate: 256))
    let stride = Time.Stride(7.25)
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let decoder = JSONDecoder()
    func check<T: Codable & Equatable>(_ key: String, _ value: T) {
        let data = try? encoder.encode(value)
        r.record(key, data.map { String(decoding: $0, as: UTF8.self) })
        r.record(key + " round trip", data.flatMap { try? decoder.decode(T.self, from: $0) } == value)
    }
    check("time", time)
    check("stride", stride)
}
