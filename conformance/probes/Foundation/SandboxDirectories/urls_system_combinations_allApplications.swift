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

func probe_Foundation_SandboxDirectories_urls_system_combinations_allApplications(_ r: Recorder) {
    let directory: FileManager.SearchPathDirectory = .allApplicationsDirectory
    let domains: [(String, FileManager.SearchPathDomainMask)] = [
        ("userSystem", [.userDomainMask, .systemDomainMask]),
        ("networkSystem", [.networkDomainMask, .systemDomainMask]),
        ("explicitPublicDomains", [.userDomainMask, .localDomainMask, .networkDomainMask, .systemDomainMask]),
    ]
    for (label, domain) in domains {
        let urls = FileManager.default.urls(for: directory, in: domain)
        r.record(label + "Count", urls.count)
        r.record(label, urls.map(urlRecord))
    }
}
