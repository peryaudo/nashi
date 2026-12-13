// SPDX-License-Identifier: Apache-2.0
// U44: enumerator(atPath:) started at a dangling link and at a link to a file.
import Foundation
import ProbeKit

private func walkPath(_ path: String) -> [String: Any] {
    guard let en = FileManager.default.enumerator(atPath: path) else { return ["isNil": true] }
    var d: [String: Any] = ["isNil": false]
    d["directoryType"] = (en.directoryAttributes?[.type] as? FileAttributeType)?.rawValue ?? "nil"
    var items: [[String: Any]] = []
    while items.count < 16, let item = en.nextObject() as? String {
        items.append(["path": item, "level": en.level,
                      "type": (en.fileAttributes?[.type] as? FileAttributeType)?.rawValue ?? "nil"])
    }
    d["items"] = items.sorted { ($0["path"] as! String) < ($1["path"] as! String) }
    return d
}

func probe_Foundation_FileManager_enumerator_path_root_dangling_and_file_link(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_path_root_dangling_and_file_link"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }
    _ = fm.createFile(atPath: base + "/f", contents: Data("f".utf8), attributes: nil)
    try! fm.createSymbolicLink(atPath: base + "/toFile", withDestinationPath: "f")
    try! fm.createSymbolicLink(atPath: base + "/dangling", withDestinationPath: "absent")
    r.record("dangling", walkPath(base + "/dangling"))
    r.record("toFile", walkPath(base + "/toFile"))
}
