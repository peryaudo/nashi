// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSUserName(_ r: Recorder) {
    let _: () -> String = NSUserName
    r.record("compiled", true)
}
