// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_euc_jp_halfwidth_kana(_ r: Recorder) {
    r.record("halfwidth_a", "\u{FF71}".canBeConverted(to: .japaneseEUC))
    r.record("halfwidth_run", "\u{FF71}\u{FF72}\u{FF73}".canBeConverted(to: .japaneseEUC))
    r.record("fullwidth_a", "\u{30A2}".canBeConverted(to: .japaneseEUC))
}
