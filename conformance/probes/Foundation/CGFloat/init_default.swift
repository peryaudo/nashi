// SPDX-License-Identifier: Apache-2.0
// init() gives positive zero.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_default(_ r: Recorder) {
    note(r, "value", CGFloat())
    r.record("sign", String(describing: CGFloat().sign))
}
