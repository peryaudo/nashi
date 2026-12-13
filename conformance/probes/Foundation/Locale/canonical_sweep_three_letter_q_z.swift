// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_three_letter_q_z(_ r: Recorder) {
    let letters: [String] = "abcdefghijklmnopqrstuvwxyz".map { String($0) }
    var inputs: [String] = []
    for a in "qrstuvwxyz".map({ String($0) }) {
        for b in letters {
            for c in letters {
                inputs += [a + b + c, a + b + c + "_US"]
            }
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
