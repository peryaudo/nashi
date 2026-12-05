// SPDX-License-Identifier: Apache-2.0
// T11: pathsMatchingExtensions(["md"]) on x.md, y.MD, z.mdx, w.md.txt, .md, q/r.md.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_t11_paths_txt_other(_ r: Recorder) {
    r.record("result", strs(["x.md", "y.MD", "z.mdx", "w.md.txt", ".md", "q/r.md"]).pathsMatchingExtensions(["md"]))
}
