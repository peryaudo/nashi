// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_stringTransform_raw_values(_ r: Recorder) {
    r.record("fullwidthToHalfwidth", StringTransform.fullwidthToHalfwidth.rawValue)
    r.record("hiraganaToKatakana", StringTransform.hiraganaToKatakana.rawValue)
    r.record("latinToArabic", StringTransform.latinToArabic.rawValue)
    r.record("latinToCyrillic", StringTransform.latinToCyrillic.rawValue)
    r.record("latinToGreek", StringTransform.latinToGreek.rawValue)
    r.record("latinToHangul", StringTransform.latinToHangul.rawValue)
    r.record("latinToHebrew", StringTransform.latinToHebrew.rawValue)
    r.record("latinToHiragana", StringTransform.latinToHiragana.rawValue)
    r.record("latinToKatakana", StringTransform.latinToKatakana.rawValue)
    r.record("latinToThai", StringTransform.latinToThai.rawValue)
    r.record("mandarinToLatin", StringTransform.mandarinToLatin.rawValue)
    r.record("stripCombiningMarks", StringTransform.stripCombiningMarks.rawValue)
    r.record("stripDiacritics", StringTransform.stripDiacritics.rawValue)
    r.record("toLatin", StringTransform.toLatin.rawValue)
    r.record("toNumericName", StringTransform.toNumericName.rawValue)
    r.record("toUnicodeName", StringTransform.toUnicodeName.rawValue)
    r.record("toXMLHex", StringTransform.toXMLHex.rawValue)
}
