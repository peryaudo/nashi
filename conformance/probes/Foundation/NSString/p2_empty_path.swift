// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p2_empty_path(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let e = ns("")
    r.record("pathComponents", e.pathComponents)
    r.record("lastPathComponent", e.lastPathComponent)
    r.record("pathExtension", e.pathExtension)
    r.record("deletingLastPathComponent", e.deletingLastPathComponent)
    r.record("deletingPathExtension", e.deletingPathExtension)
    r.record("isAbsolutePath", e.isAbsolutePath)
    r.record("appendingPathComponent", e.appendingPathComponent("a"))
    let ext = e.appendingPathExtension("txt")
    r.record("appendingPathExtension_nil", ext == nil)
    r.record("appendingPathExtension", ext ?? "<nil>")
}
