// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appendingPathComponent_isDirectory(_ r: Recorder) {
    let reference: (URL) -> (String, Bool) -> URL = URL.appendingPathComponent(_:isDirectory:)
    _ = reference
    r.record("compiled", true)
}
