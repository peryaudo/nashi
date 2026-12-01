// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p5_extension_edges_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ext300 = String(repeating: "e", count: 260)
    let texts = [".cfg", "x..", "x.y.z.w", "lib.so.1", "/x.y/z", "/x.y//", "x\t.md", "x.m d", "x.md//", "...x", "/x.y/.z", "x." + ext300]
    r.record("pathExtension", texts.map { ns($0).pathExtension.utf16.count > 20 ? "length:" + String(ns($0).pathExtension.utf16.count) : ns($0).pathExtension })
    r.record("deletingPathExtension", texts.map { ns($0).deletingPathExtension.utf16.count > 20 ? "length:" + String(ns($0).deletingPathExtension.utf16.count) : ns($0).deletingPathExtension })
}
