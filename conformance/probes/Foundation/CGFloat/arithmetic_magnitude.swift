// SPDX-License-Identifier: Apache-2.0
// magnitude of negative values.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_magnitude(_ r: Recorder) {
    note(r, "minus2.5", CGFloat(-2.5).magnitude)
    note(r, "minusZero", CGFloat(-0.0).magnitude)
    note(r, "minusInfinity", (-CGFloat.infinity).magnitude)
    r.record("minusNanSign", String(describing: (-CGFloat.nan).magnitude.sign))
}
