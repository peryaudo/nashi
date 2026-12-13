// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_region_other(_ r: Recorder) {
    let letters: [String] = "abcdefghijklmnopqrstuvwxyz".map { String($0) }
    let scripts: [String] = "Latn Cyrl Arab Deva".split(separator: " ").map { String($0) }
    var inputs: [(String, String)] = []
    for a in letters {
        for b in letters {
            for s in scripts {
                inputs.append((a + b + "_" + s + "_DE", s))
                inputs.append((a + b + "-" + s + "-IN", s))
            }
        }
    }
    var changed: [String] = []
    for (s, script) in inputs {
        autoreleasepool {
            let n = NSLocale(localeIdentifier: s)
            let id = n.languageIdentifier
            let code = n.scriptCode ?? "nil"
            if id != s.replacingOccurrences(of: "_", with: "-") || code != script {
                changed.append(s + ">" + id + "|" + code)
            }
        }
    }
    r.record("inputs", inputs.count)
    r.record("changed", changed)
}
