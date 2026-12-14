// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_URL_homeDirectory_forUser(_ r: Recorder) {
    let _: (String) -> URL? = URL.homeDirectory(forUser:)
    r.record("compiled", true)
}
