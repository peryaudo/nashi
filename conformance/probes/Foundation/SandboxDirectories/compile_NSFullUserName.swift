// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSFullUserName(_ r: Recorder) {
    let _: () -> String = NSFullUserName
    r.record("compiled", true)
}
