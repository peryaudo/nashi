// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h3_s04_hi_facts_other(_ r: Recorder) {
    let offset = 1 << 32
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
    var withReasonOrSuggestion: [Int] = []
    var withoutRest: [Int] = []
    func take(_ code: Int) -> (rest: String?, text: String) {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        let text = e.localizedDescription
        codesRead += 1
        if e.localizedFailureReason != nil || e.localizedRecoverySuggestion != nil {
            withReasonOrSuggestion.append(code)
        }
        let found = rest(code, text)
        if found == nil {
            withoutRest.append(code)
        }
        return (found, text)
    }
    var systemsRead: [Int] = []
    var pairs: [Int] = []
    var withOwnText: [Int] = []
    var withNoText: [Int] = []
    for s in Array(4 ... 6) {
        let system = offset | (s << 26)
        if rest(system, describe(system)) == tail {
            continue
        }
        systemsRead.append(s)
        for b in 2048 ... 4095 {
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
            pairs.append(pair)
            for n in 0 ... 255 {
                let code = pair | n
                let t = take(code)
                guard let found = t.rest else {
                    continue
                }
                if found == tail {
                    withNoText.append(code)
                } else if found != unknownRest && found != top {
                    withOwnText.append(code)
                }
            }
        }
    }
    r.record("systems_read", systemsRead)
    r.record("pairs", pairs.sorted())
    r.record("with_own_text", withOwnText.sorted())
    r.record("with_no_text", withNoText.sorted())
    r.record("codes_read", codesRead)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion.sorted())
    r.record("without_rest", withoutRest.sorted())
}
