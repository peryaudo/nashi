// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_suggestion_text(_ r: Recorder) {
    let codes: [Int] = [257, 513, 642, 3840, 4865]
    let errors = codes.map { NSError(domain: NSCocoaErrorDomain, code: $0) }
    r.record("suggestions", errors.map { $0.localizedRecoverySuggestion.map { [$0] } ?? [] })
}
