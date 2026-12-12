// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_short_unsigned(_ r: Recorder) {
    let us = Locale(identifier: "en_US")
    r.record("negative", String(format: "%hu %hhu", locale: us, -1 as Int32, -1 as Int32))
    r.record("negativeTwo", String(format: "%hu %hhu", locale: us, -2 as Int32, -2 as Int32))
    r.record("positive", String(format: "%hu %hhu", locale: us, 65537 as Int32, 257 as Int32))
}
