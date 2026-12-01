// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p7_component_two_parts(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("appendingPathComponent", ns("/tmp").appendingPathComponent("a/b"))
}
