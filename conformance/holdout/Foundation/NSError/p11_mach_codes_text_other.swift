// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_mach_codes_text_other(_ r: Recorder) {
    let codes: [Int] = [
        61, 62, 63, 64, 257, 1000, -2
    ]
    for code in codes {
        let e = NSError(domain: NSMachErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
