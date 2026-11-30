// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c10_isEqual_root_nil(_ r: Recorder) {
    let n = NSNumber(value: Int(1))
    r.record("nil", n.isEqual(nil))
}
