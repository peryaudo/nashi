// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_native_value_other(_ r: Recorder) {
    let x = CGFloat(-1e-10)
    r.record("native", String(x.native))
    r.record("sameBits", UInt64(x.bitPattern) == x.native.bitPattern)
}
