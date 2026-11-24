// SPDX-License-Identifier: Apache-2.0
// The deprecated withUnsafeMutableBytes with a pointer to a wider type.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_typed_uint16(_ r: Recorder) {
    var d = Data(count: 4)
    d.withUnsafeMutableBytes { (p: UnsafeMutablePointer<UInt16>) in
        p[0] = UInt16(0x0102).littleEndian
        p[1] = UInt16(0x0304).littleEndian
    }
    r.record("bytes", Array(d))
}
