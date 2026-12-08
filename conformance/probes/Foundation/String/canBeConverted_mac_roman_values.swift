// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_mac_roman_values(_ r: Recorder) {
    r.record("ascii", "abc".canBeConverted(to: .macOSRoman))
    r.record("umlaut", "\u{FC}".canBeConverted(to: .macOSRoman))
    r.record("combined", "u\u{308}".canBeConverted(to: .macOSRoman))
    r.record("cyrillic", "\u{416}".canBeConverted(to: .macOSRoman))
    r.record("euro", "\u{20AC}".canBeConverted(to: .macOSRoman))
    r.record("empty", "".canBeConverted(to: .macOSRoman))
}
