// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_transform_variety_inputs_variant(_ r: Recorder) {
    r.record("strip", "\u{141}\u{F3}d\u{17A} \u{15B}wi\u{119}ty \u{C5}ngstr\u{F6}m".applyingTransform(.stripDiacritics, reverse: false))
    r.record("lower", "LOWER Me".applyingTransform(StringTransform("Any-Lower"), reverse: false))
    r.record("unicodeName", "\u{E9}\u{3042}!".applyingTransform(.toUnicodeName, reverse: false))
    r.record("xml", "q&r<s>\u{E9}\u{3042}".applyingTransform(.toXMLHex, reverse: false))
    r.record("kataReverse", "\u{30AB}k\u{3044}\u{30FC}".applyingTransform(.hiraganaToKatakana, reverse: true))
    r.record("kataForward", "\u{304B}k\u{30A4}\u{30FC}".applyingTransform(.hiraganaToKatakana, reverse: false))
}
