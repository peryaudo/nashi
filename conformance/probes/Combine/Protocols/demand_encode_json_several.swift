// SPDX-License-Identifier: Apache-2.0
// Several demands encoded in one array.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_encode_json_several(_ r: Recorder) {
    let values: [Subscribers.Demand] = [.max(1), .unlimited, .none]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(values)
    r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
}
