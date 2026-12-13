// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_left_zero_flag(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    r.record("leftZero", String(format: "[%-05d]", locale: en, 7))
    r.record("zero", String(format: "[%05d]", locale: en, 7))
    r.record("leftZeroNil", String(format: "[%-05d]", locale: nil, 7))
}
