// SPDX-License-Identifier: Apache-2.0
// NSKeyValueChange(rawValue:) of further values.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u2_change_init_raw_other(_ r: Recorder) {
    for n in [7, 8, 16, 255] {
        r.record("raw_\(n)", NSKeyValueChange(rawValue: UInt(n)) == nil)
    }
}
