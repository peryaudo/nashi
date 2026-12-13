// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_alias_suffixes(_ r: Recorder) {
    let aliases: [String] = "sh cmn mo in iw ji jw tl no tw".split(separator: " ").map { String($0) }
    let suffixes: [String] = "_US_POSIX _Latn_US_POSIX @calendar=gregorian _US@currency=USD -Latn-US@numbers=latn _LATN_us".split(separator: " ").map { String($0) }
    var inputs: [String] = []
    for x in aliases {
        for s in suffixes {
            inputs += [x + s, x.uppercased() + s]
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
