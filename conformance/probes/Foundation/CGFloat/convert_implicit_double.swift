// SPDX-License-Identifier: Apache-2.0
// The compiler converts between CGFloat and Double implicitly.
import Foundation
import ProbeKit

private func takesDouble(_ d: Double) -> UInt64 { d.bitPattern }
private func takesCGFloat(_ c: CGFloat) -> UInt { c.bitPattern }

func probe_Foundation_CGFloat_convert_implicit_double(_ r: Recorder) {
    let cg: CGFloat = 0.1
    let d: Double = cg
    r.record("asDouble", d.bitPattern)
    r.record("argument", takesDouble(cg))
    let back: CGFloat = 0.3 as Double
    r.record("backBits", back.bitPattern)
    r.record("argumentBack", takesCGFloat(d))
    let sum: CGFloat = cg + 0.2
    let mixed: Double = cg + 0.2
    r.record("sumBits", sum.bitPattern)
    r.record("mixedBits", mixed.bitPattern)
    r.record("equal", cg == d)
    let arr: [Double] = [CGFloat(1), CGFloat(2.5)].map { Double($0) }
    r.record("array", arr.map { $0.bitPattern })
}
