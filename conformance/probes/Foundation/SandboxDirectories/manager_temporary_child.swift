// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func maskedComponent(_ component: String) -> String {
    if component == NSUserName() || component == NSFullUserName() { return "<USER>" }
    return UUID(uuidString: component) == nil ? component : "<UUID>"
}

private func maskedPath(_ path: String) -> String {
    let home = NSHomeDirectory()
    if path == home { return "~H" }
    if path.hasPrefix(home + "/") { return "~H" + path.dropFirst(home.count) }
    if path == "/" { return "OUT:/" }
    if path == "~" || path.hasPrefix("~/") { return path }
    let components = path.split(separator: "/").suffix(2)
    return "OUT:" + components.map { maskedComponent(String($0)) }.joined(separator: "/")
}

func probe_Foundation_SandboxDirectories_manager_temporary_child(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory
    r.record("child", maskedPath(url.appendingPathComponent("probe-child").path))
}
