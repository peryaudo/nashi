// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLAuthenticationChallengeSender: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLAuthenticationChallengeSender(_ r: Recorder) {
    func check<T: URLAuthenticationChallengeSender>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
