// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_narrow_unsigned(_ r: Recorder) {
    let en = Locale(identifier: "en_US")
    let sets: [(String, Int32, Int32, Int32)] = [
        ("sign", 128, 32768, Int32.min),
        ("noSign", 127, 32767, Int32.max),
    ]
    for (k, x, y, z) in sets {
        r.record(k + "_en", String(format: "%hhu|%hu|%u", locale: en, x, y, z))
        r.record(k + "_nil", String(format: "%hhu|%hu|%u", locale: nil, x, y, z))
    }
}
