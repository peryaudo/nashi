// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLComponents_reference_type(_ r: Recorder) {
    let reference: NSURLComponents.Type = URLComponents.ReferenceType.self
    _ = reference
    r.record("compiled", true)
}
