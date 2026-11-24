// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appendingPathExtension(_ r: Recorder) {
    let reference: (URL) -> (String) -> URL = URL.appendingPathExtension(_:)
    _ = reference
    r.record("compiled", true)
}
