// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_non_bmp(_ r: Recorder) {
    r.record("emojiVsBMP", "\u{1F600}".compare("\u{FFFD}").rawValue)
    r.record("literalEmojiVsBMP", "\u{1F600}".compare("\u{FF5E}", options: .literal).rawValue)
}
