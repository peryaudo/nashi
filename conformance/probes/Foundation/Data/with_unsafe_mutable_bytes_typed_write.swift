// SPDX-License-Identifier: Apache-2.0
// The deprecated withUnsafeMutableBytes with a byte pointer writes into the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_typed_write(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.withUnsafeMutableBytes { (p: UnsafeMutablePointer<UInt8>) in p[1] = 7 }
    r.record("bytes", Array(d))
}
