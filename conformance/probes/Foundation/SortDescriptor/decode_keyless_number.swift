// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_decode_keyless_number(_ r: Recorder) {
    let payload = #"{"comparison":{"rawValue":0},"order":true}"#
    let descriptor = try? JSONDecoder().decode(SortDescriptor<NSNumber>.self, from: Data(payload.utf8))
    r.record("decoded", descriptor != nil)
}
