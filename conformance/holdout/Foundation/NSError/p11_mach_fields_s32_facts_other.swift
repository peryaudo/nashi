// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_fields_s32_facts_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    var withText: [Int] = []
    var withReasonOrSuggestion: [Int] = []
    var read = 0
    for s in 32 ... 63 {
        for b in [17, 18, 19, 20, 4094] {
            for n in 0 ... 1 {
                let code = (s << 26) | (b << 14) | n
                let e = NSError(domain: NSMachErrorDomain, code: code)
                read += 1
                if e.localizedDescription != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
                    withText.append(code)
                }
                if e.localizedFailureReason != nil || e.localizedRecoverySuggestion != nil {
                    withReasonOrSuggestion.append(code)
                }
            }
        }
    }
    r.record("with_text", withText)
    r.record("codes_read", read)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion)
}
