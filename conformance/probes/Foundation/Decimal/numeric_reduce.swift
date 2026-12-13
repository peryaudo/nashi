// SPDX-License-Identifier: Apache-2.0
// Decimal through generic AdditiveArithmetic and Numeric code.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_numeric_reduce(_ r: Recorder) {
    func total<T: AdditiveArithmetic>(_ xs: [T]) -> T { xs.reduce(.zero, +) }
    func product<T: Numeric>(_ xs: [T]) -> T { xs.reduce(1, *) }
    let xs = [dec("1.1"), dec("2.2"), dec("3.3")]
    r.record("total", total(xs).description)
    r.record("product", product(xs).description)
    r.record("zero", Decimal.zero.description)
}
