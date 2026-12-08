// SPDX-License-Identifier: Apache-2.0
// native gives the stored Double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_native_value(_ r: Recorder) {
    let x = CGFloat(1.5)
    r.record("native", String(x.native))
    r.record("sameBits", UInt64(x.bitPattern) == x.native.bitPattern)
}
