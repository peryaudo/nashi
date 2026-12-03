// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h4_others_s56_hi_text(_ r: Recorder) {
    let offset = 0
    let template = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    guard let marker = template.range(of: "987654321") else {
        r.record("template", template)
        return
    }
    let head = String(template[..<marker.lowerBound])
    let tail = String(template[marker.upperBound...])
    func describe(_ code: Int) -> String {
        NSError(domain: NSMachErrorDomain, code: code).localizedDescription
    }
    func rest(_ code: Int, _ text: String) -> String? {
        let start = head + String(code)
        return text.hasPrefix(start) ? String(text.dropFirst(start.count)) : nil
    }
    let unknownRest = rest(16383, describe(16383))
    var codesRead = 0
    var descriptions: [(Int, String)] = []
    func take(_ code: Int) -> (rest: String?, text: String) {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        let text = e.localizedDescription
        codesRead += 1
        _ = (e.localizedFailureReason, e.localizedRecoverySuggestion)
        let found = rest(code, text)
        if found == nil {
            descriptions.append((code, text))
        }
        return (found, text)
    }
    var systemsRead: [Int] = []
    var pairs: [Int] = []
    for s in Array(56 ... 63) {
        let system = offset | (s << 26)
        if rest(system, describe(system)) == tail {
            continue
        }
        systemsRead.append(s)
        for b in 2048 ... 4094 {
            let pair = system | (b << 14)
            let top = rest(pair | 16383, describe(pair | 16383))
            var qualifies = top != nil && top == unknownRest
            if !qualifies {
                for n in 0 ... 3 {
                    let low = rest(pair | n, describe(pair | n))
                    if low == nil || low != top {
                        qualifies = true
                        break
                    }
                }
            }
            if !qualifies {
                continue
            }
            var ownText = false
            for n in 0 ... 255 {
                let found = rest(pair | n, describe(pair | n))
                if found == nil || (found != tail && found != unknownRest && found != top) {
                    ownText = true
                    break
                }
            }
            if !ownText {
                continue
            }
            pairs.append(pair)
            for n in 256 ... 16382 {
                let code = pair | n
                let t = take(code)
                guard let found = t.rest else {
                    continue
                }
                if found != tail && found != unknownRest && found != top {
                    descriptions.append((code, t.text))
                }
            }
        }
    }
    r.record("systems_read", systemsRead)
    r.record("pairs", pairs.sorted())
    r.record("codes_read", codesRead)
    for (code, text) in descriptions.sorted(by: { $0.0 < $1.0 }) {
        r.record("\(code)_description", text)
    }
}
