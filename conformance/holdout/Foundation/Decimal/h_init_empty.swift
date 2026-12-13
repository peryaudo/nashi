// SPDX-License-Identifier: Apache-2.0
// init() in a comparison and a product.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_init_empty(_ r: Recorder) {
    let x = Decimal()
    r.record("less_than_one", x < 1)
    r.record("product", (x * dec("55.5")).description)
    r.record("sign", String(describing: x.sign))
}
