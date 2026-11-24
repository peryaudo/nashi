// SPDX-License-Identifier: Apache-2.0
// Boundary: the deprecated mutable form returns the closure's result without writing.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_typed_returns_value(_ r: Recorder) {
    var d = Data([8, 9])
    let v: UInt8 = d.withUnsafeMutableBytes { (p: UnsafeMutablePointer<UInt8>) in p[1] }
    r.record("value", v)
    r.record("bytes", Array(d))
}
