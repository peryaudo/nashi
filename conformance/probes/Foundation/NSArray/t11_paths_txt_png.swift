// SPDX-License-Identifier: Apache-2.0
// T11: pathsMatchingExtensions(['txt', 'png']) on a.txt, b.TXT, c.png, d, e.txt.bak, .txt, dir/f.txt, g..
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_t11_paths_txt_png(_ r: Recorder) {
    r.record("result", strs(["a.txt", "b.TXT", "c.png", "d", "e.txt.bak", ".txt", "dir/f.txt", "g."]).pathsMatchingExtensions(["txt", "png"]))
}
