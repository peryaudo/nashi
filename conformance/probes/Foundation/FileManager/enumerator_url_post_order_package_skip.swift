// SPDX-License-Identifier: Apache-2.0
// U42: skipsPackageDescendants together with includesDirectoriesPostOrder.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

func probe_Foundation_FileManager_enumerator_url_post_order_package_skip(_ r: Recorder) {
    let base = fm.temporaryDirectory.path + "/nashi_FM_enumerator_url_post_order_package_skip"
    try? fm.removeItem(atPath: base)
    defer { try? fm.removeItem(atPath: base) }
    try! fm.createDirectory(atPath: base + "/t/d/p.app/inner", withIntermediateDirectories: true, attributes: nil)
    _ = fm.createFile(atPath: base + "/t/d/p.app/inner/f.txt", contents: Data("x".utf8), attributes: nil)

    let en = fm.enumerator(at: URL(fileURLWithPath: base + "/t"), includingPropertiesForKeys: nil, options: [.includesDirectoriesPostOrder, .skipsPackageDescendants], errorHandler: nil)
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
