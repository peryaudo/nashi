// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p11_cocoa_suggestion_facts(_ r: Recorder) {
    let codes: [Int] = [257, 513, 642, 3840, 4865]
    let errors = codes.map { NSError(domain: NSCocoaErrorDomain, code: $0) }
    r.record("userInfo_count_before", errors.map { $0.userInfo.count })
    r.record("suggestion_is_nil", errors.map { $0.localizedRecoverySuggestion == nil })
    r.record("userInfo_count_after", errors.map { $0.userInfo.count })
}
