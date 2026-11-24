// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_shift_jis(_ r: Recorder) {
    r.record("kana", "\u{3042}\u{30A2}".canBeConverted(to: .shiftJIS))
    r.record("accent", "\u{E9}".canBeConverted(to: .shiftJIS))
}
