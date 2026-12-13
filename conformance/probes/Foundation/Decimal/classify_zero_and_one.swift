// SPDX-License-Identifier: Apache-2.0
// The classification properties of 0, 1 and -1 (U6).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_classify_zero_and_one(_ r: Recorder) {
    for (label, x) in [("zero", Decimal(0)), ("one", Decimal(1)), ("minus_one", Decimal(-1))] {
        r.record(label + "_class", String(describing: x.floatingPointClass))
        r.record(label + "_sign", String(describing: x.sign))
        r.record(label + "_flags", [
            "isCanonical": x.isCanonical, "isFinite": x.isFinite, "isInfinite": x.isInfinite, "isNaN": x.isNaN,
            "isNormal": x.isNormal, "isSignMinus": x.isSignMinus, "isSignaling": x.isSignaling,
            "isSignalingNaN": x.isSignalingNaN, "isSubnormal": x.isSubnormal, "isZero": x.isZero,
        ])
    }
}
