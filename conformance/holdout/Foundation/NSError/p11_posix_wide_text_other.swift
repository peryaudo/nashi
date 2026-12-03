// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_posix_wide_text_other(_ r: Recorder) {
    let codes: [Int] = [
        (1 << 32) + 2, (3 << 32) + 200, 1 << 33, (1 << 33) + 22, (1 << 31) + 1, -(1 << 31) - 1,
        Int.max - 1
    ]
    for code in codes {
        let e = NSError(domain: NSPOSIXErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
