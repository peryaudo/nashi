// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_URL_currentDirectory(_ r: Recorder) {
    let _: () -> URL = URL.currentDirectory
    r.record("compiled", true)
}
