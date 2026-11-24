// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_japanese_euc(_ r: Recorder) {
    r.record("kanji", "\u{6F22}".canBeConverted(to: .japaneseEUC))
    r.record("euro", "\u{20AC}".canBeConverted(to: .japaneseEUC))
}
