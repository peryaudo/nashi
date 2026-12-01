// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_lastPathComponent_string(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: String = ns("/tmp/a.b").lastPathComponent
    r.record("lastPathComponent", v)
}
