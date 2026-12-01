// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p7_appendingPathComponent_edges_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let t = ns("usr")
    r.record("leading_separator", t.appendingPathComponent("//y"))
    r.record("trailing_separator", t.appendingPathComponent("y//"))
    r.record("empty_component", t.appendingPathComponent(""))
    r.record("two_components", t.appendingPathComponent("c//d"))
    r.record("doubled_receiver", ns("usr///").appendingPathComponent("x"))
    r.record("relative_receiver", ns("/").appendingPathComponent("x"))
    r.record("dot_dot", t.appendingPathComponent("."))
}
