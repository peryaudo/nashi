// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_resolveSymlinksInPath(_ r: Recorder) {
    let reference: (inout URL) -> Void = { $0.resolveSymlinksInPath() }
    _ = reference
    r.record("compiled", true)
}
