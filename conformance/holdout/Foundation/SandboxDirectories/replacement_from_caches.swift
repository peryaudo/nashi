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

private func parentShape(_ url: URL) -> String {
    let parent = url.deletingLastPathComponent().path
    return maskedPath(parent).split(separator: "/", omittingEmptySubsequences: false).map { component in
        if UUID(uuidString: String(component)) != nil { return "<UUID>" }
        return String(component.map { $0.isASCII && $0.isNumber ? "#" : $0 })
    }.joined(separator: "/")
}

private func volumeNumber(_ path: String, manager: FileManager) -> UInt64? {
    let attributes = try? manager.attributesOfFileSystem(forPath: path)
    return (attributes?[.systemNumber] as? NSNumber)?.uint64Value
}

func probe_Foundation_SandboxDirectories_replacement_from_caches(_ r: Recorder) {
    let manager = FileManager.default
    let referenceParent = URL(fileURLWithPath: NSHomeDirectory() + "/Library/Caches", isDirectory: true)
    let reference = referenceParent.appendingPathComponent("probe-reference", isDirectory: false)
    let referenceVolume = volumeNumber(referenceParent.path, manager: manager)
    var created: [URL] = []
    defer {
        for url in Set(created) {
            try? manager.removeItem(at: url)
        }
    }

    do {
        for call in ["first", "second"] {
            let url = try manager.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                      appropriateFor: reference, create: false)
            created.append(url)
            var isDirectory: ObjCBool = false
            let exists = manager.fileExists(atPath: url.path, isDirectory: &isDirectory)
            r.record(call + "Parent", parentShape(url))
            r.record(call + "ExistsAsDirectory", exists && isDirectory.boolValue)
            let replacementVolume = volumeNumber(url.path, manager: manager)
            let sameVolume = referenceVolume.flatMap { reference in
                replacementVolume.map { $0 == reference }
            }
            r.record(call + "SameVolume", sameVolume)
        }
        r.record("distinctPaths", created[0].path != created[1].path)
    } catch {
        r.record("error", errorRecord(error))
    }
}
