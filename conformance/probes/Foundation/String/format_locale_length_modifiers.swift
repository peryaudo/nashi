// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_length_modifiers(_ r: Recorder) {
    r.record("german", String(format: "[%hd][%hhd][%hu][%hhu][%ld][%lld][%i]", locale: Locale(identifier: "de_DE"),
        Int32(70000), Int32(300), Int32(70000), Int32(300), 1234567890, Int64(-1234567890123), Int32(1234567)))
    r.record("french", String(format: "[%hd][%hhd][%hu][%hhu][%ld][%lld][%i]", locale: Locale(identifier: "fr_FR"),
        Int32(70000), Int32(300), Int32(70000), Int32(300), 1234567890, Int64(-1234567890123), Int32(1234567)))
}
