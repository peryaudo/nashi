// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_folding_diacritic_phrase(_ r: Recorder) {
    r.record("value", "cr\u{E8}me br\u{FB}l\u{E9}e".folding(options: .diacriticInsensitive, locale: nil))
}
