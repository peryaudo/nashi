// SPDX-License-Identifier: Apache-2.0
// negate() of the greatest finite magnitude.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_negate_extremes(_ r: Recorder) {
    var x = Decimal.greatestFiniteMagnitude
    x.negate()
    r.record("is_least", x == Decimal.leastFiniteMagnitude)
    r.record("sign", String(describing: x.sign))
}
