// SPDX-License-Identifier: Apache-2.0
// U44: enumerator(at:) started at a dangling link and at a link to a file.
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

func probe_Foundation_FileManager_enumerator_url_root_dangling_and_file_link(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_root_dangling_and_file_link"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }
    _ = fm.createFile(atPath: base + "/f", contents: Data("f".utf8), attributes: nil)
    try! fm.createSymbolicLink(atPath: base + "/toFile", withDestinationPath: "f")
    try! fm.createSymbolicLink(atPath: base + "/dangling", withDestinationPath: "absent")
    r.record("dangling", walkURL(base + "/dangling", base, isDirectory: false))
    r.record("toFile", walkURL(base + "/toFile", base, isDirectory: false))
}
