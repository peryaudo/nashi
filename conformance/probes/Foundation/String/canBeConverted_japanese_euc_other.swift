// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_japanese_euc_other(_ r: Recorder) {
    r.record("katakana", "\u{30A2}".canBeConverted(to: .japaneseEUC))
    r.record("emoji", "\u{1F600}".canBeConverted(to: .japaneseEUC))
    r.record("ascii", "abc".canBeConverted(to: .japaneseEUC))
}
