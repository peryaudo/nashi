// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the encoded form of the unlimited demand.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Protocols_demand_encode_json_unlimited(_ r: Recorder) {
    let values: [Subscribers.Demand] = [.unlimited]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(values)
    r.record("json", data.map { String(decoding: $0, as: UTF8.self) })
}
