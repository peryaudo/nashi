// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x12_delete_then_append_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let paths = ["/x/y/z", "x", "x/y//"]
    r.record("rebuilt", paths.map { ns(ns($0).deletingLastPathComponent).appendingPathComponent(ns($0).lastPathComponent) })
}
