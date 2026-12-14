// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_URL_applicationSupportDirectory(_ r: Recorder) {
    let read: () -> URL = { URL.applicationSupportDirectory }
    _ = read
    r.record("compiled", true)
}
