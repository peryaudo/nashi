// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h1_s04_lo_facts_other(_ r: Recorder) {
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
    for s in Array(4 ... 6) {
        let system = offset | (s << 26)
        if rest(system, describe(system)) == tail {
            continue
        }
        systemsRead.append(s)
        var otherRests: [String] = []
        var classes: [Int] = []
        var lowNumbersDiffer: [Int] = []
        for b in 0 ... 2047 {
            let pair = system | (b << 14)
            var low: [String?] = []
            for n in 0 ... 3 {
                low.append(take(pair | n).rest)
            }
            let top = take(pair | 16383).rest
            let kind: Int
            if let top {
                if top == tail {
                    kind = 0
                } else if top == unknownRest {
                    kind = 1
                } else if let i = otherRests.firstIndex(of: top) {
                    kind = i + 2
                } else {
                    otherRests.append(top)
                    kind = otherRests.count + 1
                }
            } else {
                kind = -1
            }
            let c = classes.count
            if c >= 3, classes[c - 1] == kind, classes[c - 2] == b - 1 {
                classes[c - 2] = b
            } else {
                classes += [b, b, kind]
            }
            if low.contains(where: { $0 == nil || $0 != top }) {
                lowNumbersDiffer.append(b)
            }
        }
        r.record("s\(s)_classes", classes)
        r.record("s\(s)_other_rests_count", otherRests.count)
        r.record("s\(s)_low_numbers_differ", lowNumbersDiffer)
    }
    r.record("systems_read", systemsRead)
    r.record("codes_read", codesRead)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion.sorted())
    r.record("without_rest", withoutRest.sorted())
}
