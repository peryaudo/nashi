// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p5_extension_edges(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let ext300 = String(repeating: "e", count: 300)
    let texts = [".tiff", "a.", "a.b.c", "a.tar.gz", "/a.b/c", "/a.b/", "a .txt", "a.t xt", "a.txt/", "..a", "a.b/.c", "a." + ext300]
    r.record("pathExtension", texts.map { ns($0).pathExtension.utf16.count > 20 ? "length:" + String(ns($0).pathExtension.utf16.count) : ns($0).pathExtension })
    r.record("deletingPathExtension", texts.map { ns($0).deletingPathExtension.utf16.count > 20 ? "length:" + String(ns($0).deletingPathExtension.utf16.count) : ns($0).deletingPathExtension })
}
