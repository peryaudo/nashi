// SPDX-License-Identifier: Apache-2.0
// The classification properties of NaN (U6).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_classify_nan(_ r: Recorder) {
    for (label, x) in [("nan", Decimal.nan), ("quiet", Decimal.quietNaN)] {
        r.record(label + "_class", String(describing: x.floatingPointClass))
        r.record(label + "_sign", String(describing: x.sign))
        r.record(label + "_flags", [
            "isCanonical": x.isCanonical, "isFinite": x.isFinite, "isInfinite": x.isInfinite, "isNaN": x.isNaN,
            "isNormal": x.isNormal, "isSignMinus": x.isSignMinus, "isSignaling": x.isSignaling,
            "isSignalingNaN": x.isSignalingNaN, "isSubnormal": x.isSubnormal, "isZero": x.isZero,
        ])
    }
}
