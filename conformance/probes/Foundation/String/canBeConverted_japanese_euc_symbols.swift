// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_japanese_euc_symbols(_ r: Recorder) {
    r.record("won", "\u{20A9}".canBeConverted(to: .japaneseEUC))
    r.record("tradeMark", "\u{2122}".canBeConverted(to: .japaneseEUC))
    r.record("kanji", "\u{8A9E}".canBeConverted(to: .japaneseEUC))
}
