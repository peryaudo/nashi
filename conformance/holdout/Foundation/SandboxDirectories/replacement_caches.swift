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

private func replacementShape(_ path: String) -> String {
    let components = maskedPath(path).split(separator: "/", omittingEmptySubsequences: false)
    return components.map { component in
        let text = String(component)
        let prefix = text.hasPrefix("OUT:") ? "OUT:" : ""
        let value = String(text.dropFirst(prefix.count))
        return prefix + (UUID(uuidString: value) != nil ? "<UUID>" :
            String(value.map { $0.isASCII && $0.isNumber ? "#" : $0 }))
    }.joined(separator: "/")
}

private func urlRecord(_ url: URL) -> [String: Any] {
    let path = url.path
    let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
    let trailingSlash = url.hasDirectoryPath && !path.hasSuffix("/") ? "/" : ""
    return [
        "isFileURL": url.isFileURL,
        "hasDirectoryPath": url.hasDirectoryPath,
        "path": replacementShape(path),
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

func probe_Foundation_SandboxDirectories_replacement_caches(_ r: Recorder) {
    let manager = FileManager.default
    let reference = URL(fileURLWithPath: NSHomeDirectory() + "/Library/Caches/probe-reference")
    var created: [URL] = []
    defer {
        for url in Set(created) {
            try? manager.removeItem(at: url)
        }
    }
    do {
        let first = try manager.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                    appropriateFor: reference, create: false)
        created.append(first)
        r.record("url", urlRecord(first))
        r.record("existsAsDirectory", isDirectory(first.path))
        let second = try manager.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                     appropriateFor: reference, create: false)
        created.append(second)
        r.record("sameOnSecondCall", first.path == second.path)
    } catch {
        r.record("error", errorRecord(error))
    }
}
