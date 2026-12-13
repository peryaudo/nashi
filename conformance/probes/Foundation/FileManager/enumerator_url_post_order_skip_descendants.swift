// SPDX-License-Identifier: Apache-2.0
// U42: skipDescendants() on the first visit of a directory while post-order is set.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

private func walk(_ root: URL, _ r: Recorder, key: String, skipAt: String) {
    let en = fm.enumerator(at: root, includingPropertiesForKeys: nil, options: [.includesDirectoriesPostOrder], errorHandler: nil)
    var seq: [String] = [], post: [Bool] = [], levels: [Int] = []
    while seq.count < 32, let u = en?.nextObject() as? URL {
        let name = u.lastPathComponent
        let isPost = en?.isEnumeratingDirectoryPostOrder ?? false
        seq.append(name)
        post.append(isPost)
        levels.append(en?.level ?? -1)
        if name == skipAt && !isPost { en?.skipDescendants() }
    }
    r.record(key, ["sequence": seq, "postOrder": post, "levels": levels])
}

func probe_Foundation_FileManager_enumerator_url_post_order_skip_descendants(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_skip_descendants"
    try? fm.removeItem(atPath: base)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/t/a/b/c", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/t/a/b/c/f.txt", contents: Data("x".utf8), attributes: nil)

    let root = URL(fileURLWithPath: base + "/t")
    walk(root, r, key: "skipLevel1", skipAt: "a")
    walk(root, r, key: "skipLevel2", skipAt: "b")
}
