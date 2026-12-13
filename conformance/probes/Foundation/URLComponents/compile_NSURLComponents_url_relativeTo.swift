// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_url_relativeTo(_ r: Recorder) {
    let o = NSURLComponents()
    let reference: (URL?) -> URL? = o.url(relativeTo:)
    _ = reference
    r.record("compiled", true)
}
