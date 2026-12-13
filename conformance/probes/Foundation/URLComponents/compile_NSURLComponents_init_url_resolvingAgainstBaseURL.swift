// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_NSURLComponents_init_url_resolvingAgainstBaseURL(_ r: Recorder) {
    let reference: (URL, Bool) -> NSURLComponents? = NSURLComponents.init(url:resolvingAgainstBaseURL:)
    _ = reference
    r.record("compiled", true)
}
