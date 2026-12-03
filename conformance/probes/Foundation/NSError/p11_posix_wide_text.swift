// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_posix_wide_text(_ r: Recorder) {
    let codes: [Int] = [
        (1 << 32) + 13, (1 << 32) + 108, 1 << 32, (1 << 31) - 1, 1 << 31, Int.max, Int.min
    ]
    for code in codes {
        let e = NSError(domain: NSPOSIXErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
