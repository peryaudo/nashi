// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v7_bool_full_width_Y(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("boolValue", ns("\u{FF39}").boolValue)
}
