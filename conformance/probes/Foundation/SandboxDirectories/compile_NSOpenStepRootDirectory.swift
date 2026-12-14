// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSOpenStepRootDirectory(_ r: Recorder) {
    let _: () -> String = NSOpenStepRootDirectory
    r.record("compiled", true)
}
