// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_single_text_other(_ r: Recorder) {
    let codes: [Int] = [
        2000, -300, 1 << 15, (1 << 14) + 1, (2 << 26) + 3, (1 << 32) + 2, (1 << 32) + 300
    ]
    for code in codes {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
