// SPDX-License-Identifier: Apache-2.0
// NSDecimalCopy copies the source (U5).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_nsdecimalcopy_value(_ r: Recorder) {
    var source = dec("-98.76")
    var destination = Decimal(1)
    NSDecimalCopy(&destination, &source)
    r.record("destination", rep(destination))
    r.record("source", source.description)
}
