// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLAuthenticationChallenge: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLAuthenticationChallenge(_ r: Recorder) {
    let type: AnyObject.Type = URLAuthenticationChallenge.self
    _ = type
    r.record("compiled", true)
}
