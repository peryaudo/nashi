// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_unsigned_negative(_ r: Recorder) {
    r.record("us", String(format: "[%hhu][%hu][%u]", locale: Locale(identifier: "en_US"),
        Int32(-1), Int32(-1), Int32(-1)))
    r.record("nil", String(format: "[%hhu][%hu][%u]", locale: nil, Int32(-1), Int32(-1), Int32(-1)))
}
