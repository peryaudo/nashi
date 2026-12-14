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

private func urlRecord(_ url: URL) -> [String: Any] {
    let path = url.path
    let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
    let trailingSlash = url.hasDirectoryPath && !path.hasSuffix("/") ? "/" : ""
    return [
        "isFileURL": url.isFileURL,
        "hasDirectoryPath": url.hasDirectoryPath,
        "path": maskedPath(path),
        "matchesFileURLSpelling": encoded.map { url.absoluteString == "file://" + $0 + trailingSlash } ?? false,
    ]
}

func probe_Foundation_SandboxDirectories_current_directory_documents(_ r: Recorder) {
    let manager = FileManager.default
    let previous = manager.currentDirectoryPath
    guard manager.changeCurrentDirectoryPath(NSHomeDirectory() + "/Documents") else {
        r.record("changedDirectory", false)
        return
    }
    defer { _ = manager.changeCurrentDirectoryPath(previous) }
    let url = URL.currentDirectory()
    r.record("url", urlRecord(url))
    r.record("matchesManager", url.path == manager.currentDirectoryPath)
}
