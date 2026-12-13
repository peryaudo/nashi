// SPDX-License-Identifier: Apache-2.0
// U44: URL enumerator at links with absolute destinations.
import Foundation
import ProbeKit

private func rel(_ path: String, _ base: String) -> String {
    var forms = ["/private" + base, base]
    if base.hasPrefix("/private") { forms.append(String(base.dropFirst(8))) }
    for form in forms {
        if path == form { return "." }
        if path.hasPrefix(form + "/") { return String(path.dropFirst(form.count + 1)) }
    }
    return path
}

private func walkURL(_ path: String, _ base: String, isDirectory: Bool) -> [String: Any] {
    var errors: [[String: Any]] = []
    let root = URL(fileURLWithPath: path, isDirectory: isDirectory)
    let en = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil, options: [], errorHandler: { url, error in
        let ns = error as NSError
        errors.append(["url": rel(url.path, base), "domain": ns.domain, "code": ns.code])
        return true
    })
    var items: [[String: Any]] = []
    while items.count < 16, let url = en?.nextObject() as? URL {
        items.append(["path": rel(url.path, base), "level": en?.level ?? -1])
    }
    return ["isNil": en == nil, "items": items.sorted { ($0["path"] as! String) < ($1["path"] as! String) }, "errors": errors]
}

func probe_Foundation_FileManager_enumerator_url_root_absolute_link(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_root_absolute_link"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/store/shelf", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/store/shelf/item.dat", contents: Data("abc".utf8), attributes: nil)
    try! fm.createSymbolicLink(atPath: base + "/alias", withDestinationPath: base + "/store")
    try! fm.createSymbolicLink(atPath: base + "/broken", withDestinationPath: base + "/nowhere/leaf")
    r.record("alias", walkURL(base + "/alias", base, isDirectory: false))
    r.record("broken", walkURL(base + "/broken", base, isDirectory: false))
}
