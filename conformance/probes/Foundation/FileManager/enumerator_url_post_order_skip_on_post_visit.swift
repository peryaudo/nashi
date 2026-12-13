// SPDX-License-Identifier: Apache-2.0
// U42: skipDescendants() on the post-order visit of a directory.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

func probe_Foundation_FileManager_enumerator_url_post_order_skip_on_post_visit(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_skip_on_post_visit"
    try? fm.removeItem(atPath: base)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/t/a/b/c", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/t/a/b/c/f.txt", contents: Data("x".utf8), attributes: nil)

    let en = fm.enumerator(at: URL(fileURLWithPath: base + "/t"), includingPropertiesForKeys: nil, options: [.includesDirectoriesPostOrder], errorHandler: nil)
    var seq: [String] = [], post: [Bool] = [], levels: [Int] = []
    while seq.count < 32, let u = en?.nextObject() as? URL {
        let name = u.lastPathComponent
        let isPost = en?.isEnumeratingDirectoryPostOrder ?? false
        seq.append(name)
        post.append(isPost)
        levels.append(en?.level ?? -1)
        if name == "c" && isPost { en?.skipDescendants() }
    }
    r.record("sequence", seq)
    r.record("postOrder", post)
    r.record("levels", levels)
}
