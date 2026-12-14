// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_decode_selector_keyless_nsstring(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"order":true}"#
    let descriptor = try? JSONDecoder().decode(SortDescriptor<NSString>.self, from: Data(payload.utf8))
    r.record("decoded", descriptor != nil)
}
