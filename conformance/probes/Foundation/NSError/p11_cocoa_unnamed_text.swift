// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_unnamed_text(_ r: Recorder) {
    let codes: [Int] = [
        0, 1, 3, 5, 254, 265, 515, 519, 641, 643, 4098, 4100, 4867, -1
    ]
    for code in codes {
        let e = NSError(domain: NSCocoaErrorDomain, code: code)
        r.record("\(code)_description", e.localizedDescription)
        r.record("\(code)_failureReason", e.localizedFailureReason.map { [$0] } ?? [])
        r.record("\(code)_suggestion", e.localizedRecoverySuggestion.map { [$0] } ?? [])
    }
}
