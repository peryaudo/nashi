// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func isDirectory(_ path: String) -> Bool {
    var directory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &directory) && directory.boolValue
}

func probe_Foundation_SandboxDirectories_temporary_string_directory(_ r: Recorder) {
    r.record("existsAsDirectory", isDirectory(NSTemporaryDirectory()))
}
