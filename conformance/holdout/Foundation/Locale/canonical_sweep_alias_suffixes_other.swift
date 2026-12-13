// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_alias_suffixes_other(_ r: Recorder) {
    let aliases: [String] = "sh cmn mo in iw ji jw tl no hbs".split(separator: " ").map { String($0) }
    let suffixes: [String] = "_RS_POSIX -Cyrl-RS_POSIX @collation=phonebook _HR@numbers=latn -latn-Gb@calendar=buddhist _cyrl_md".split(separator: " ").map { String($0) }
    var inputs: [String] = []
    for x in aliases {
        for s in suffixes {
            inputs += [x + s, x.prefix(1).uppercased() + x.dropFirst() + s]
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
