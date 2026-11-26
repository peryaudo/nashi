// SPDX-License-Identifier: Apache-2.0
// The encoded form of a finite demand.
// The public set observes the same behavior with other inputs in demand_encode_json_max.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_encode_json_max_other(_ r: Recorder) {
    let values: [Subscribers.Demand] = [.max(11)]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(values)
    r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
}
