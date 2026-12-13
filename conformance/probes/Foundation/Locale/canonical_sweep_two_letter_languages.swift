// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_two_letter_languages(_ r: Recorder) {
    let letters: [String] = "abcdefghijklmnopqrstuvwxyz".map { String($0) }
    var inputs: [String] = []
    for a in letters {
        for b in letters {
            let x = a + b
            inputs += [x, x + "_US", x + "-US", x + "_Latn", x + "-Latn", x + "_Latn_US", x + "-Latn-US"]
        }
    }
    var changed: [String] = []
    for s in inputs {
        autoreleasepool {
            let c = Locale.canonicalIdentifier(from: s)
            let l = Locale.canonicalLanguageIdentifier(from: s)
            if c != s || l != s.replacingOccurrences(of: "_", with: "-") {
                changed.append(s + ">" + c + "|" + l)
            }
        }
    }
    r.record("inputs", inputs.count)
    r.record("changed", changed)
}
