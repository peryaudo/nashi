// SPDX-License-Identifier: Apache-2.0
// init(_: CGFloat) copies the value.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_copy(_ r: Recorder) {
    note(r, "value", CGFloat(CGFloat(-2.5)))
    note(r, "nan", CGFloat(CGFloat(nan: 3, signaling: false)))
}
