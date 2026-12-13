// SPDX-License-Identifier: Apache-2.0
// Compile probe: the declaration api-docs records for Decimal.init(string:locale:).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_compile_init_string_locale(_ r: Recorder) {
    let f: (String, Locale?) -> Decimal? = { Decimal(string: $0, locale: $1) }
    let g: (String) -> Decimal? = { Decimal(string: $0) }
    _ = (f, g)
    r.record("compiled", true)
}
