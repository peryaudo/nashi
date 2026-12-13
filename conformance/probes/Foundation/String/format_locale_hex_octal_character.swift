// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_hex_octal_character(_ r: Recorder) {
    r.record("german", String(format: "[%x][%X][%o][%c][%C]", locale: Locale(identifier: "de_DE"),
        Int32(1234567), Int32(1234567), Int32(1234567), Int32(65), Int32(0x1234)))
    r.record("french", String(format: "[%x][%X][%o][%c][%C]", locale: Locale(identifier: "fr_FR"),
        Int32(1234567), Int32(1234567), Int32(1234567), Int32(65), Int32(0x1234)))
}
