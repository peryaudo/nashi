// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_text(_ r: Recorder) {
    let codes: [Int] = [4, 260, 987654321]
    let errors = codes.map { NSError(domain: NSCocoaErrorDomain, code: $0) }
    r.record("descriptions", errors.map { $0.localizedDescription })
    r.record("failureReasons", errors.map { $0.localizedFailureReason.map { [$0] } ?? [] })
    r.record("suggestions", errors.map { $0.localizedRecoverySuggestion.map { [$0] } ?? [] })
}
