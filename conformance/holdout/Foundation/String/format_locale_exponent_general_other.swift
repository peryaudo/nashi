// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_exponent_general_other(_ r: Recorder) {
    r.record("swiss", String(format: "[%.4e][%+E][%.2g][%g]", locale: Locale(identifier: "de_CH"),
        -98765.4321, 0.00025, 98765.0, -2500000.5))
    r.record("italian", String(format: "[%.4e][%+E][%.2g][%g]", locale: Locale(identifier: "it_IT"),
        -98765.4321, 0.00025, 98765.0, -2500000.5))
}
