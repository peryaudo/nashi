// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SandboxDirectories_compile_NSSearchPathForDirectoriesInDomains(_ r: Recorder) {
    let _: (FileManager.SearchPathDirectory, FileManager.SearchPathDomainMask, Bool) -> [String] = NSSearchPathForDirectoriesInDomains
    r.record("compiled", true)
}
