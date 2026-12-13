// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_diacritic_two_options(_ r: Recorder) {
    r.record("french", "\u{E0} la cr\u{E8}me \u{E7}a".folding(options: .diacriticInsensitive, locale: nil))
    r.record("both", "\u{C9}COLE \u{E9}t\u{E9}".folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil))
}
