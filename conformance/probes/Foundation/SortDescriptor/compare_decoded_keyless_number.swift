// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compare_decoded_keyless_number(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<NSNumber>.self, from: Data(payload.utf8))
        r.record("comparison", descriptor.compare(NSNumber(value: 1), NSNumber(value: 2)).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
