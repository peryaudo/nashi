// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_URLRequest_init(_ r: Recorder) {
    let f: (URL) -> URLRequest = { URLRequest(url: $0) }
    _ = f
    let g: (URL, URLRequest.CachePolicy, TimeInterval) -> URLRequest = { URLRequest(url: $0, cachePolicy: $1, timeoutInterval: $2) }
    _ = g
    r.record("compiled", true)
}
