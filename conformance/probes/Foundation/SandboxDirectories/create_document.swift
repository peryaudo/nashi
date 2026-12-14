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

private func errorRecord(_ error: Error) -> [String: Any] {
    let error = error as NSError
    var record: [String: Any] = [
        "domain": error.domain,
        "code": error.code,
        "userInfoKeys": error.userInfo.keys.sorted(),
    ]
    if let path = error.userInfo[NSFilePathErrorKey] as? String {
        record["filePath"] = maskedPath(path)
    }
    return record
}

private func isDirectory(_ path: String) -> Bool {
    var directory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &directory) && directory.boolValue
}

func probe_Foundation_SandboxDirectories_create_document(_ r: Recorder) {
    let manager = FileManager.default
    let expected = NSHomeDirectory() + "/Documents"
    let existed = manager.fileExists(atPath: expected)
    defer {
        if !existed && manager.fileExists(atPath: expected) {
            try? manager.removeItem(atPath: expected)
        }
    }
    do {
        let created = try manager.url(for: .documentDirectory, in: .userDomainMask,
                                      appropriateFor: nil, create: true)
        r.record("url", urlRecord(created))
        r.record("existsAsDirectory", isDirectory(created.path))
        let attributes = try manager.attributesOfItem(atPath: created.path)
        r.record("posixPermissions", (attributes[.posixPermissions] as? NSNumber)?.intValue)
        let withoutCreate = try manager.url(for: .documentDirectory, in: .userDomainMask,
                                            appropriateFor: nil, create: false)
        r.record("matchesWithoutCreate", created == withoutCreate)
    } catch {
        r.record("error", errorRecord(error))
    }
}
