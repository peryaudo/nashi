// SPDX-License-Identifier: Apache-2.0
// init(_: Float) widens the Float.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_from_float(_ r: Recorder) {
    note(r, "tenth", CGFloat(Float(0.1)))
    note(r, "greatest", CGFloat(Float.greatestFiniteMagnitude))
}
