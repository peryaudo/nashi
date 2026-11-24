// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_deletingPathExtension(_ r: Recorder) {
    let reference: (URL) -> () -> URL = URL.deletingPathExtension
    _ = reference
    r.record("compiled", true)
}
