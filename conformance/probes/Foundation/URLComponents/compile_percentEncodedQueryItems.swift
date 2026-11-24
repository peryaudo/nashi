// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_percentEncodedQueryItems(_ r: Recorder) {
    let reference: WritableKeyPath<URLComponents, [URLQueryItem]?> = \.percentEncodedQueryItems
    _ = reference
    r.record("compiled", true)
}
