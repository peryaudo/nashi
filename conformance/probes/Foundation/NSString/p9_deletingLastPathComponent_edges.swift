// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p9_deletingLastPathComponent_edges(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["a/b/c", "a", "/a/b/", "//a", "a/b//", "~/a", "~"]
    r.record("deletingLastPathComponent", texts.map { ns($0).deletingLastPathComponent })
}
