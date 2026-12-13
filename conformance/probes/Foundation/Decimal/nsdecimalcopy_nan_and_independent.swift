// SPDX-License-Identifier: Apache-2.0
// NSDecimalCopy of NaN, and a copy unchanged by later changes of the source.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalcopy_nan_and_independent(_ r: Recorder) {
    var nan = Decimal.nan
    var destination = Decimal(1)
    NSDecimalCopy(&destination, &nan)
    r.record("nan", destination.isNaN)
    var source = Decimal(7)
    var copy = Decimal()
    NSDecimalCopy(&copy, &source)
    source += 1
    r.record("copy", copy.description)
}
