// SPDX-License-Identifier: Apache-2.0
// T11: pathsMatchingExtensions(["jpg", "gif"]) on a.jpg, b.gif, c.png, d.jpg.gif, e.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_t11_paths_txt_png_other(_ r: Recorder) {
    r.record("result", strs(["a.jpg", "b.gif", "c.png", "d.jpg.gif", "e"]).pathsMatchingExtensions(["jpg", "gif"]))
}
