// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_url_relativeTo(_ r: Recorder) {
    let reference: (URLComponents) -> (URL?) -> URL? = URLComponents.url(relativeTo:)
    _ = reference
    r.record("compiled", true)
}
