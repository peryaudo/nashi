// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_ranges_facts_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let codes: [Int] = Array(-500 ... -401) + Array(1101 ... 1200) + Array(1701 ... 1800) + Array(27701 ... 27800)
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
