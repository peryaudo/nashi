// SPDX-License-Identifier: Apache-2.0
// == between representations of one value (U9).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_equality_representations(_ r: Recorder) {
    r.record("trailing_zeros", Decimal(1) == dec("1.000"))
    r.record("exponent_forms", dec("100") == dec("1e2"))
    r.record("sign", Decimal(1) == Decimal(-1))
    r.record("close", dec("1.00000000000000000000000000000000000001") == 1)
}
