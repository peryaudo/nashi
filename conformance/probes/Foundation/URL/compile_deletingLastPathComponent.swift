// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_deletingLastPathComponent(_ r: Recorder) {
    let reference: (URL) -> () -> URL = URL.deletingLastPathComponent
    _ = reference
    r.record("compiled", true)
}
