// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_ranges_facts(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let codes: [Int] = Array(-400 ... -99) + Array(999 ... 1100) + Array(1599 ... 1700) + Array(27599 ... 27700)
    var withText: [Int] = []
    var withReasonOrSuggestion: [Int] = []
    for code in codes {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        if e.localizedDescription != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
            withText.append(code)
        }
        if e.localizedFailureReason != nil || e.localizedRecoverySuggestion != nil {
            withReasonOrSuggestion.append(code)
        }
    }
    r.record("with_text", withText)
    r.record("codes_read", codes.count)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion)
}
