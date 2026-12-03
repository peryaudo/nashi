// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h4_s04_b02_facts_other(_ r: Recorder) {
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
    func runs(_ values: [Int]) -> [Int] {
        var out: [Int] = []
        for v in values.sorted() {
            if let last = out.last, last == v - 1 {
                out[out.count - 1] = v
            } else {
                out += [v, v]
            }
        }
        return out
    }
    var systemsRead: [Int] = []
    var pairs: [Int] = []
    var withOwnText: [Int] = []
    var withNoText: [Int] = []
    let groups: [([Int], [Int])] = [
        ([4], [2]),
        ([4], [3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 4095]),
        (Array(5 ... 6), Array(0 ... 16) + [4095]),
    ]
    for (systems, subsystems) in groups {
        for s in systems {
            let system = offset | (s << 26)
            if rest(system, describe(system)) == tail {
                continue
            }
            if !systemsRead.contains(s) {
                systemsRead.append(s)
            }
            for b in subsystems {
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
                for n in 256 ... 16382 {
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
    }
    r.record("systems_read", systemsRead)
    r.record("pairs", pairs.sorted())
    r.record("with_own_text", withOwnText.sorted())
    r.record("no_text_runs", runs(withNoText))
    r.record("codes_read", codesRead)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion.sorted())
    r.record("without_rest", withoutRest.sorted())
}
