// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_h5_text(_ r: Recorder) {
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
    let pairRest = rest(offset - 1, describe(offset - 1))
    for code in (offset - 16384) ... (offset - 1) {
        let t = take(code)
        guard let found = t.rest, found != tail else {
            continue
        }
        if found != unknownRest && found != pairRest {
            descriptions.append((code, t.text))
        }
    }
    r.record("codes_read", codesRead)
    for (code, text) in descriptions.sorted(by: { $0.0 < $1.0 }) {
        r.record("\(code)_description", text)
    }
}
