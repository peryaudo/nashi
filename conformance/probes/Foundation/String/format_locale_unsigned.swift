// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_unsigned(_ r: Recorder) {
    r.record("german", String(format: "[%u][%lu][%llu][%012u]", locale: Locale(identifier: "de_DE"),
        UInt32(4000000000), UInt.max, UInt64(1234567), UInt32(1234)))
    r.record("french", String(format: "[%u][%lu][%llu][%012u]", locale: Locale(identifier: "fr_FR"),
        UInt32(4000000000), UInt.max, UInt64(1234567), UInt32(1234)))
}
