// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_flags_width_other(_ r: Recorder) {
    r.record("swiss", String(format: "[%+010d][% 10.1f][%-+10d][%.5d]", locale: Locale(identifier: "de_CH"),
        -54321, 98765.25, 54321, -321))
    r.record("italian", String(format: "[%+010d][% 10.1f][%-+10d][%.5d]", locale: Locale(identifier: "it_IT"),
        -54321, 98765.25, 54321, -321))
}
