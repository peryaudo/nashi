// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLCredential: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLCredential(_ r: Recorder) {
    let type: AnyObject.Type = URLCredential.self
    _ = type
    r.record("compiled", true)
}
