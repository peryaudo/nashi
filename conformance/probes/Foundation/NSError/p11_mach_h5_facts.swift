// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h5_facts(_ r: Recorder) {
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
    let pairRest = rest(offset - 1, describe(offset - 1))
    var withOwnText: [Int] = []
    var withUnknownCodeText: [Int] = []
    for code in (offset - 16384) ... (offset - 1) {
        let t = take(code)
        guard let found = t.rest, found != tail else {
            continue
        }
        if found == unknownRest {
            withUnknownCodeText.append(code)
        } else if found != pairRest {
            withOwnText.append(code)
        }
    }
    r.record("with_own_text", withOwnText.sorted())
    r.record("unknown_code_text_runs", runs(withUnknownCodeText))
    r.record("codes_read", codesRead)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion.sorted())
    r.record("without_rest", withoutRest.sorted())
}
