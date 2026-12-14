// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSHomeDirectory(_ r: Recorder) {
    let _: () -> String = NSHomeDirectory
    r.record("compiled", true)
}
