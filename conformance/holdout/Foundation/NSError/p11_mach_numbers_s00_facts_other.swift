// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_numbers_s00_facts_other(_ r: Recorder) {
    let unknown = NSError(domain: NSMachErrorDomain, code: 987654321).localizedDescription
    let subsystems = Array(0 ... 16) + [4095]
    var pairs: [Int] = []
    var withText: [Int] = []
    var withReasonOrSuggestion: [Int] = []
    var read = 0
    for s in 0 ... 15 {
        for b in subsystems {
            var pairHasText = false
            for n in 0 ... 3 {
                let code = (s << 26) | (b << 14) | n
                let d = NSError(domain: NSMachErrorDomain, code: code).localizedDescription
                if d != unknown.replacingOccurrences(of: "987654321", with: String(code)) {
                    pairHasText = true
                }
            }
            if !pairHasText {
                continue
            }
            pairs.append((s << 26) | (b << 14))
            for n in [256, 257, 300, 1000, 4096, 8191, 16382] {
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
    r.record("pairs", pairs)
    r.record("with_text", withText)
    r.record("codes_read", read)
    r.record("with_failureReason_or_suggestion", withReasonOrSuggestion)
}
