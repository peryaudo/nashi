// SPDX-License-Identifier: Apache-2.0
// U43: post order with a shallow walk, another tree.
import Foundation
import ProbeKit

private func walk(_ root: String) -> [[String: Any]] {
    let en = FileManager.default.enumerator(at: URL(fileURLWithPath: root, isDirectory: true), includingPropertiesForKeys: nil,
                                            options: [.includesDirectoriesPostOrder, .skipsSubdirectoryDescendants], errorHandler: nil)
    var visits: [[String: Any]] = []
    while visits.count < 16, let url = en?.nextObject() as? URL {
        visits.append(["name": url.lastPathComponent, "level": en?.level ?? -1,
                       "postOrder": en?.isEnumeratingDirectoryPostOrder ?? false])
    }
    return visits
}

func probe_Foundation_FileManager_enumerator_url_post_order_shallow_other(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_shallow_other"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/r/lib/inner", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/r/lib/m.dat", contents: Data("abc".utf8), attributes: nil)
    r.record("visits", walk(base + "/r"))
}
