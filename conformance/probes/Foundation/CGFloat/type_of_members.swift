// SPDX-License-Identifier: Apache-2.0
// The dynamic types members return.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_of_members(_ r: Recorder) {
    let x = CGFloat(1.5)
    r.record("native", String(describing: type(of: x.native)))
    r.record("magnitude", String(describing: type(of: x.magnitude)))
    r.record("distance", String(describing: type(of: x.distance(to: 2))))
    r.record("exponent", String(describing: type(of: x.exponent)))
    r.record("exponentBitPattern", String(describing: type(of: x.exponentBitPattern)))
    r.record("significandBitPattern", String(describing: type(of: x.significandBitPattern)))
    r.record("bitPattern", String(describing: type(of: x.bitPattern)))
}
