// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p9_deletingLastPathComponent_edges_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["x/y", "xyz", "/x/", "///x", "x//y///", "~/x/y", "~x"]
    r.record("deletingLastPathComponent", texts.map { ns($0).deletingLastPathComponent })
}
