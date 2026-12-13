// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_boundaries_variant(_ r: Recorder) {
    r.record("asciiControls", "\u{1}\u{1F}\u{7F}".canBeConverted(to: .ascii))
    r.record("asciiFirstBeyond", "\u{80}".canBeConverted(to: .ascii))
    r.record("latinLast", "\u{FE}\u{FF}".canBeConverted(to: .isoLatin1))
    r.record("latinFirstBeyond", "a\u{101}".canBeConverted(to: .isoLatin1))
    r.record("macRomanAccent", "\u{E8}\u{F1}".canBeConverted(to: .macOSRoman))
    r.record("macRomanHiragana", "\u{3044}".canBeConverted(to: .macOSRoman))
    r.record("eucKanji", "\u{5B57}".canBeConverted(to: .japaneseEUC))
    r.record("eucLatinAccent", "\u{E9}".canBeConverted(to: .japaneseEUC))
}
