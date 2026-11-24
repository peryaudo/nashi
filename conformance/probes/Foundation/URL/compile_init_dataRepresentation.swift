// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_init_dataRepresentation(_ r: Recorder) {
    let reference: (Data, URL?, Bool) -> URL? = URL.init(dataRepresentation:relativeTo:isAbsolute:)
    _ = reference
    r.record("compiled", true)
}
