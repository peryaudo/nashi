// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_url(_ r: Recorder) {
    let o = NSURLComponents()
    let value: URL? = o.url
    _ = value
    r.record("compiled", true)
}
