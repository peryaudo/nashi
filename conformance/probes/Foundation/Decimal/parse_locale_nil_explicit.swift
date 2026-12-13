// SPDX-License-Identifier: Apache-2.0
// An explicit nil locale beside the default argument (U2).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_locale_nil_explicit(_ r: Recorder) {
    r.record("explicit", text(Decimal(string: "3.25", locale: nil)))
    r.record("default", text(Decimal(string: "3.25")))
    r.record("comma", text(Decimal(string: "3,25", locale: nil)))
}
