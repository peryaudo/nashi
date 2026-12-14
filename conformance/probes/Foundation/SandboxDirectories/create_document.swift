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
    if path == "~" || path.hasPrefix("~/") { return path }
    let components = path.split(separator: "/").map(String.init)
    let anchor = ["Contents", "Resources", "RuntimeRoot"]
    if let runtime = components.indices.dropLast(3).first(where: { index in
        components[index].hasSuffix(".simruntime") &&
            Array(components[(index + 1)...(index + 3)]) == anchor
    }) {
        let relative = components.dropFirst(runtime + 4).map { maskedComponent($0) }
        return "OUT:<RUNTIME>/" + relative.joined(separator: "/")
    }
    let prefix = path.hasPrefix("/") ? "/" : ""
    return "OUT:" + prefix + components.map { maskedComponent($0) }.joined(separator: "/")
}

private func percentEncodedPath(_ path: String) -> String {
    // URL path characters, excluding semicolon per Foundation's path character set.
    let allowed = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!$&'()*+,=:@/".utf8)
    let hex = Array("0123456789ABCDEF".utf8)
    var encoded: [UInt8] = []
    for byte in path.utf8 {
        if allowed.contains(byte) {
            encoded.append(byte)
        } else {
            encoded.append(0x25)
            encoded.append(hex[Int(byte >> 4)])
            encoded.append(hex[Int(byte & 0x0F)])
        }
    }
    return String(decoding: encoded, as: UTF8.self)
}

private func urlRecord(_ url: URL) -> [String: Any] {
    let path = url.path
    let encoded = percentEncodedPath(path)
    let trailingSlash = url.hasDirectoryPath && !path.hasSuffix("/") ? "/" : ""
    return [
        "isFileURL": url.isFileURL,
        "hasDirectoryPath": url.hasDirectoryPath,
        "path": maskedPath(path),
        "matchesFileURLSpelling": url.absoluteString == "file://" + encoded + trailingSlash,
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
