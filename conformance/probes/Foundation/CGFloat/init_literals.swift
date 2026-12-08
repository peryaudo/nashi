// SPDX-License-Identifier: Apache-2.0
// Float and integer literals and their initializers.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_literals(_ r: Recorder) {
    let a: CGFloat = 0.1
    let b: CGFloat = 3
    note(r, "floatLiteral", a)
    note(r, "integerLiteral", b)
    note(r, "initFloatLiteral", CGFloat(floatLiteral: 0.5))
    note(r, "initIntegerLiteral", CGFloat(integerLiteral: -4))
}
