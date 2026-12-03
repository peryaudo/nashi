// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h2_s26_facts_other(_ r: Recorder) {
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
    var withText: [Int] = []
    for s in Array(26 ... 27) {
        let system = offset | (s << 26)
        if rest(system, describe(system)) != tail {
            continue
        }
        systemsRead.append(s)
        for b in 0 ... 4095 {
            for n in [0, 16383] {
                let code = system | (b << 14) | n
                let t = take(code)
                if t.rest != tail {
                    withText.append(code)
                }
            }
        }
    }
    r.record("systems_read", systemsRead)
    r.record("with_text", withText.sorted())
    r.record("codes_read", codesRead)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion.sorted())
    r.record("without_rest", withoutRest.sorted())
}
