// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSHomeDirectoryForUser(_ r: Recorder) {
    let _: (String?) -> String? = NSHomeDirectoryForUser
    r.record("compiled", true)
}
