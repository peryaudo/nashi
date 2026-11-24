// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_append_queryItems(_ r: Recorder) {
    let reference: (inout URL, [URLQueryItem]) -> Void = { $0.append(queryItems: $1) }
    _ = reference
    r.record("compiled", true)
}
