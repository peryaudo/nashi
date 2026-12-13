// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_modifiers_unsigned_other(_ r: Recorder) {
    r.record("swiss", String(format: "[%hd][%hhu][%u][%lu][%lld]", locale: Locale(identifier: "de_CH"),
        Int32(-40000), Int32(-1), UInt32(3000000000), UInt(7654321), Int64.max))
    r.record("italian", String(format: "[%hd][%hhu][%u][%lu][%lld]", locale: Locale(identifier: "it_IT"),
        Int32(-40000), Int32(-1), UInt32(3000000000), UInt(7654321), Int64.max))
}
