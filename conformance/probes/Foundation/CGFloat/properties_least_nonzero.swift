// SPDX-License-Identifier: Apache-2.0
// Classification and parts of CGFloat.leastNonzeroMagnitude.
import Foundation
import ProbeKit

private func spell(_ x: CGFloat) -> String {
    String(Double(bitPattern: UInt64(x.bitPattern)))
}

private func classify(_ r: Recorder, _ x: CGFloat) {
    r.record("bits", x.bitPattern)
    r.record("isNormal", x.isNormal)
    r.record("isFinite", x.isFinite)
    r.record("isZero", x.isZero)
    r.record("isSubnormal", x.isSubnormal)
    r.record("isInfinite", x.isInfinite)
    r.record("isNaN", x.isNaN)
    r.record("isSignalingNaN", x.isSignalingNaN)
    r.record("isCanonical", x.isCanonical)
    r.record("sign", String(describing: x.sign))
    r.record("exponent", x.exponent)
    r.record("exponentBitPattern", x.exponentBitPattern)
    r.record("significandBitPattern", x.significandBitPattern)
    r.record("significandWidth", x.significandWidth)
    r.record("significand", spell(x.significand))
    r.record("ulp", spell(x.ulp))
    r.record("nextUp", spell(x.nextUp))
    r.record("nextUpBits", x.nextUp.bitPattern)
    r.record("binade", spell(x.binade))
}

func probe_Foundation_CGFloat_properties_least_nonzero(_ r: Recorder) {
    classify(r, CGFloat.leastNonzeroMagnitude)
}
