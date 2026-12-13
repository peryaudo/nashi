// SPDX-License-Identifier: Apache-2.0
// Classification properties of other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_classify_values(_ r: Recorder) {
    for (label, x) in [("fraction", dec("-0.25")), ("huge", dec("4e120")), ("small", dec("4e-120")), ("nan", Decimal(0) + Decimal.nan)] {
        r.record(label + "_class", String(describing: x.floatingPointClass))
        r.record(label + "_sign", String(describing: x.sign))
        r.record(label + "_flags", [
            "isCanonical": x.isCanonical, "isFinite": x.isFinite, "isInfinite": x.isInfinite, "isNaN": x.isNaN,
            "isNormal": x.isNormal, "isSignMinus": x.isSignMinus, "isSignaling": x.isSignaling,
            "isSignalingNaN": x.isSignalingNaN, "isSubnormal": x.isSubnormal, "isZero": x.isZero,
        ])
    }
}
