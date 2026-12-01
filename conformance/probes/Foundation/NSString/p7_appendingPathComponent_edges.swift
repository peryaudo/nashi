// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p7_appendingPathComponent_edges(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let t = ns("/tmp")
    r.record("leading_separator", t.appendingPathComponent("/x"))
    r.record("trailing_separator", t.appendingPathComponent("x/"))
    r.record("empty_component", t.appendingPathComponent(""))
    r.record("two_components", t.appendingPathComponent("a/b"))
    r.record("doubled_receiver", ns("/tmp//").appendingPathComponent("x"))
    r.record("relative_receiver", ns("a/").appendingPathComponent("x"))
    r.record("dot_dot", t.appendingPathComponent(".."))
}
