// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_init_url_resolvingAgainstBaseURL(_ r: Recorder) {
    let reference: (URL, Bool) -> URLComponents? = URLComponents.init(url:resolvingAgainstBaseURL:)
    _ = reference
    r.record("compiled", true)
}
