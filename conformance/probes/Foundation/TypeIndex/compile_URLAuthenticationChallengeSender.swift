// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLAuthenticationChallengeSender: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLAuthenticationChallengeSender(_ r: Recorder) {
    let type: Any.Type = (any URLAuthenticationChallengeSender).self
    _ = type
    r.record("compiled", true)
}
