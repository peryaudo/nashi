// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func isDirectory(_ path: String) -> Bool {
    var directory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &directory) && directory.boolValue
}

func probe_Foundation_SandboxDirectories_home_directories(_ r: Recorder) {
    let home = NSHomeDirectory()
    for relative in ["Documents", "Library", "Library/Caches", "Library/Preferences", "tmp", "SystemData"] {
        r.record(relative, isDirectory(home + "/" + relative))
    }
}
