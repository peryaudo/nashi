// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_mac_roman(_ r: Recorder) {
    r.record("accent", "\u{E9}".canBeConverted(to: .macOSRoman))
    r.record("kana", "\u{3042}".canBeConverted(to: .macOSRoman))
}
