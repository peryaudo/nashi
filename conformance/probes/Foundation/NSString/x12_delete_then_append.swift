// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x12_delete_then_append(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let paths = ["/a/b", "a/b", "/a/b/"]
    r.record("rebuilt", paths.map { ns(ns($0).deletingLastPathComponent).appendingPathComponent(ns($0).lastPathComponent) })
}
