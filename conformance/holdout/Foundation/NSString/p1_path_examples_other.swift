// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_path_examples_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("pathComponents", ["usr/bin", "/usr/bin", "bin"].map { ns($0).pathComponents })
    r.record("lastPathComponent", ["/usr/lib/libz.dylib", "/usr/lib/", "lib///"].map { ns($0).lastPathComponent })
    r.record("pathExtension", ["/usr/libz.dylib", ".hidden.cfg", "/usr/lib..so"].map { ns($0).pathExtension })
    r.record("appendingPathComponent", ["/usr", "/usr/", "/", ""].map { ns($0).appendingPathComponent("lib") })
    r.record("appendingPathExtension", ["/usr/a.old", "/usr/a.", "/usr/"].map { ns($0).appendingPathExtension("gz") ?? "<nil>" })
    r.record("deletingLastPathComponent", ["/usr/lib/libz.dylib", "/usr/lib/", "/usr", "libz.dylib"].map { ns($0).deletingLastPathComponent })
    r.record("deletingPathExtension", ["/usr/libz.dylib", "/usr/", "Foo.app/", "a..b", ".cfg"].map { ns($0).deletingPathExtension })
}
