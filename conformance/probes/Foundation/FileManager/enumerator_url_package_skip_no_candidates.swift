// SPDX-License-Identifier: Apache-2.0
// Package skipping over a tree of suffixless directories and regular files with package suffixes.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_enumerator_url_package_skip_no_candidates(_ r: Recorder) {
    let fm = FileManager.default
    let base = fm.temporaryDirectory.path + "/nashi_FM_package_skip_no_candidates"
    try? fm.removeItem(atPath: base)
    try! fm.createDirectory(atPath: base + "/t/app/bundle", withIntermediateDirectories: true, attributes: nil)
    defer { try? fm.removeItem(atPath: base) }

    for name in ["t/x.app", "t/app/y.bundle", "t/app/bundle/z.rtfd", "t/app/bundle/leaf"] {
        _ = fm.createFile(atPath: base + "/" + name, contents: Data("x".utf8), attributes: nil)
    }

    func visited(_ options: FileManager.DirectoryEnumerationOptions) -> [String] {
        var seen: [String] = []
        let enumerator = fm.enumerator(at: URL(fileURLWithPath: base + "/t"), includingPropertiesForKeys: nil,
                                       options: options, errorHandler: nil)
        while let url = enumerator?.nextObject() as? URL {
            // Components after the root "t", so the container path never enters the record.
            let parts = url.pathComponents
            let start = parts.lastIndex(of: "t").map { $0 + 1 } ?? parts.endIndex
            seen.append(parts[start...].joined(separator: "/"))
        }
        return seen.sorted()
    }
    r.record("skipsPackages", visited([.skipsPackageDescendants]))
    r.record("noOptions", visited([]))
}
