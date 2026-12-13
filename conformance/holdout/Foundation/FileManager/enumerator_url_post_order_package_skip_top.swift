// SPDX-License-Identifier: Apache-2.0
// U42: package skipping with post-order, package directly below the root.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

func probe_Foundation_FileManager_enumerator_url_post_order_package_skip_top(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_package_skip_top"
    try? fm.removeItem(atPath: base)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/w/q.bundle/res", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/w/q.bundle/res/g.dat", contents: Data("yz".utf8), attributes: nil)

    let en = fm.enumerator(at: URL(fileURLWithPath: base + "/w"), includingPropertiesForKeys: nil, options: [.skipsPackageDescendants, .includesDirectoriesPostOrder], errorHandler: nil)
    var seq: [String] = [], post: [Bool] = [], levels: [Int] = []
    while seq.count < 32, let u = en?.nextObject() as? URL {
        seq.append(u.lastPathComponent)
        post.append(en?.isEnumeratingDirectoryPostOrder ?? false)
        levels.append(en?.level ?? -1)
    }
    r.record("sequence", seq)
    r.record("postOrder", post)
    r.record("levels", levels)
}
