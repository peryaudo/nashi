// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_euc_jp(_ r: Recorder) {
    r.record("kana_a", "\u{3042}a".maximumLengthOfBytes(using: .japaneseEUC))
    r.record("ascii", "abc".maximumLengthOfBytes(using: .japaneseEUC))
    r.record("empty", "".maximumLengthOfBytes(using: .japaneseEUC))
}
