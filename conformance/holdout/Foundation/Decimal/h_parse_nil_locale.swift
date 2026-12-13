// SPDX-License-Identifier: Apache-2.0
// Parsing with no locale argument.
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_parse_nil_locale(_ r: Recorder) {
    r.record("negative", text(Decimal(string: "-9.25")))
    r.record("comma", text(Decimal(string: "9,25")))
    r.record("letters", text(Decimal(string: "nine")))
}
