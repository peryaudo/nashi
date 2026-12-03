// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_single_text(_ r: Recorder) {
    let codes: [Int] = [
        1000, -100, -400, 1 << 14, 16383, (1 << 26) - 1, 1 << 26, 5 << 26, 1650, 27650,
        (1 << 32) + 5, (1 << 32) + 61
    ]
    for code in codes {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
