// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compare_decoded_selector_nsstring_length(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"keyString":"length","order":true}"#
    do {
        let descriptor = try JSONDecoder().decode(SortDescriptor<NSString>.self, from: Data(payload.utf8))
        let first = NSString(string: "alpha")
        let second = NSString(string: "beta")
        r.record("comparison", descriptor.compare(first, second).rawValue)
    } catch {
        r.record("decode_failed", true)
    }
}
