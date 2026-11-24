// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLQueryItem_reference_type(_ r: Recorder) {
    let reference: NSURLQueryItem.Type = URLQueryItem.ReferenceType.self
    _ = reference
    r.record("compiled", true)
}
