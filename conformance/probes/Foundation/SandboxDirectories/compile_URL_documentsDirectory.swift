// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_URL_documentsDirectory(_ r: Recorder) {
    let read: () -> URL = { URL.documentsDirectory }
    _ = read
    r.record("compiled", true)
}
