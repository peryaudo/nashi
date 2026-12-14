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

func probe_Foundation_SandboxDirectories_search_system_combinations_allApplications(_ r: Recorder) {
    let directory: FileManager.SearchPathDirectory = .allApplicationsDirectory
    let domains: [(String, FileManager.SearchPathDomainMask)] = [
        ("userSystem", [.userDomainMask, .systemDomainMask]),
        ("networkSystem", [.networkDomainMask, .systemDomainMask]),
        ("explicitPublicDomains", [.userDomainMask, .localDomainMask, .networkDomainMask, .systemDomainMask]),
    ]
    for (label, domain) in domains {
        let expanded = NSSearchPathForDirectoriesInDomains(directory, domain, true)
        let literal = NSSearchPathForDirectoriesInDomains(directory, domain, false)
        let urls = FileManager.default.urls(for: directory, in: domain)
        r.record(label + "Expanded", expanded.map(maskedPath))
        r.record(label + "Literal", literal.map(maskedPath))
        r.record(label + "MatchesURL", expanded.enumerated().map { index, path in
            urls.indices.contains(index) && path == urls[index].path
        })
    }
}
