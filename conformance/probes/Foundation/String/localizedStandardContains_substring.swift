// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_localizedStandardContains_substring(_ r: Recorder) {
    let text = "[Café noir]".dropFirst().dropLast()
    r.record("match", text.localizedStandardContains("-CAFE-".dropFirst().dropLast()))
    r.record("outside", text.localizedStandardContains("["))

    let hyphenatedText = "xalpha-beta-gammax".dropFirst().dropLast()
    let needle = "xbeta!".dropFirst().dropLast()
    r.record("contains", hyphenatedText.localizedStandardContains(needle))
}
