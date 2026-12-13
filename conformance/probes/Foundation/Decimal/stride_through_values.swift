// SPDX-License-Identifier: Apache-2.0
// stride(from:through:by:) and stride(from:to:by:) over Decimal.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_stride_through_values(_ r: Recorder) {
    r.record("through", stride(from: dec("0"), through: dec("1"), by: dec("0.1")).map { $0.description })
    r.record("to", stride(from: dec("1"), to: dec("0"), by: dec("-0.25")).map { $0.description })
}
