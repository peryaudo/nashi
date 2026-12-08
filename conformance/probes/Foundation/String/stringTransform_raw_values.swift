// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_stringTransform_raw_values(_ r: Recorder) {
    r.record("fullwidthToHalfwidth", StringTransform.fullwidthToHalfwidth.rawValue)
    r.record("hiraganaToKatakana", StringTransform.hiraganaToKatakana.rawValue)
    r.record("latinToKatakana", StringTransform.latinToKatakana.rawValue)
    r.record("stripCombiningMarks", StringTransform.stripCombiningMarks.rawValue)
    r.record("stripDiacritics", StringTransform.stripDiacritics.rawValue)
    r.record("toLatin", StringTransform.toLatin.rawValue)
    r.record("toUnicodeName", StringTransform.toUnicodeName.rawValue)
    r.record("toXMLHex", StringTransform.toXMLHex.rawValue)
}
