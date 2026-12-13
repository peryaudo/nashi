// SPDX-License-Identifier: Apache-2.0
// U42: skipDescendents() on an inner directory while post-order is set.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

func probe_Foundation_FileManager_enumerator_url_post_order_skip_descendents_inner(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_skip_descendents_inner"
    try? fm.removeItem(atPath: base)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/w/k/l/m/n", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/w/k/l/m/n/g.dat", contents: Data("yz".utf8), attributes: nil)

    let en = fm.enumerator(at: URL(fileURLWithPath: base + "/w"), includingPropertiesForKeys: nil, options: [.includesDirectoriesPostOrder], errorHandler: nil)
    var seq: [String] = [], post: [Bool] = [], levels: [Int] = []
    while seq.count < 32, let u = en?.nextObject() as? URL {
        let name = u.lastPathComponent
        let isPost = en?.isEnumeratingDirectoryPostOrder ?? false
        seq.append(name)
        post.append(isPost)
        levels.append(en?.level ?? -1)
        if name == "m" && !isPost { en?.skipDescendents() }
    }
    r.record("sequence", seq)
    r.record("postOrder", post)
    r.record("levels", levels)
}
