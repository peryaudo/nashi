// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_init_url(_ r: Recorder) {
    let f: (URL) -> NSURLRequest = { NSURLRequest(url: $0) }
    _ = f
    r.record("compiled", true)
}
