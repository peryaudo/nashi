// SPDX-License-Identifier: Apache-2.0
// Classification of results of arithmetic.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_classify_after_arithmetic(_ r: Recorder) {
    let cancel = dec("2.5") - dec("2.5")
    r.record("cancel_zero", cancel.isZero)
    r.record("cancel_sign_minus", cancel.isSignMinus)
    r.record("cancel_class", String(describing: cancel.floatingPointClass))
    let negative = 0 - dec("0.1")
    r.record("negative_sign", String(describing: negative.sign))
    r.record("negative_normal", negative.isNormal)
}
