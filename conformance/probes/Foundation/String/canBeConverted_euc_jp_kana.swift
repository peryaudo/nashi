// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_euc_jp_kana(_ r: Recorder) {
    r.record("kana", "\u{3042}\u{30AB}".canBeConverted(to: .japaneseEUC))
    r.record("accent", "\u{E9}".canBeConverted(to: .japaneseEUC))
    r.record("greek", "\u{3B1}".canBeConverted(to: .japaneseEUC))
    r.record("ascii", "abc".canBeConverted(to: .japaneseEUC))
}
