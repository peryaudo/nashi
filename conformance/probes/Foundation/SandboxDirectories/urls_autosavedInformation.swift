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

func probe_Foundation_SandboxDirectories_urls_autosavedInformation(_ r: Recorder) {
    let directory: FileManager.SearchPathDirectory = .autosavedInformationDirectory
    let domains: [(String, FileManager.SearchPathDomainMask)] = [
        ("user", .userDomainMask), ("local", .localDomainMask),
        ("network", .networkDomainMask), ("system", .systemDomainMask),
        ("all", .allDomainsMask), ("empty", []),
    ]
    for (label, domain) in domains {
        let urls = FileManager.default.urls(for: directory, in: domain)
        r.record(label + "Count", urls.count)
        r.record(label, urls.map(urlRecord))
    }
}
