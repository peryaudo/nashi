// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_a_i(_ r: Recorder) {
    let letters: [String] = "abcdefghijklmnopqrstuvwxyz".map { String($0) }
    let scripts: [String] = "Adlm Arab Aran Armn Beng Cans Cher Cyrl Deva Ethi Fony Geor Grek Gujr Guru Hang Hani Hans Hant Hebr Java Jpan Kata Khmr Knda Kore Laoo Latn Meet Mlym Mong Mtei Mymr Nkoo Olck Orya Rohg Scri Sinh Syrc Taml Telu Tfng Thaa Thai Tibt Vaii Yiii".split(separator: " ").map { String($0) }
    var languages: [String] = []
    for a in "abcdefghi".map({ String($0) }) {
        for b in letters {
            languages.append(a + b)
        }
    }
    var inputs: [(String, String)] = []
    for x in languages {
        for s in scripts {
            inputs.append((x + "_" + s, s))
            inputs.append((x + "-" + s, s))
        }
        inputs.append((x + "_Latn_US", "Latn"))
        inputs.append((x + "-Latn-US", "Latn"))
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
