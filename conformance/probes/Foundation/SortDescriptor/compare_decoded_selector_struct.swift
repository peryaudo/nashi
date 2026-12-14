// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct Row {
    let key: Int
}

func probe_Foundation_SortDescriptor_compare_decoded_selector_struct(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"keyString":"key","order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<Row>.self, from: Data(payload.utf8))
        r.record("comparison", descriptor.compare(Row(key: 1), Row(key: 2)).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
