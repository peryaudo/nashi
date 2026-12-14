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

private func isDirectory(_ path: String) -> Bool {
    var directory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &directory) && directory.boolValue
}

func probe_Foundation_SandboxDirectories_group_unentitled_alternate(_ r: Recorder) {
    let manager = FileManager.default
    let identifier = "group.com.example.nashi.other"
    let first = manager.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    r.record("sameOnSecondCall", first == manager.containerURL(forSecurityApplicationGroupIdentifier: identifier))
    guard let url = first else {
        r.record("url", nil)
        return
    }
    let home = NSHomeDirectory().split(separator: "/")
    let group = url.path.split(separator: "/")
    let shared = zip(home, group).prefix(while: { $0.0 == $0.1 }).count
    r.record("url", urlRecord(url))
    r.record("unsharedHomeCount", home.count - shared)
    r.record("groupSuffix", group.dropFirst(shared).map { maskedComponent(String($0)) })
    r.record("directoryExists", isDirectory(url.path))
    r.record("cachesExists", isDirectory(url.appendingPathComponent("Library/Caches").path))
}
