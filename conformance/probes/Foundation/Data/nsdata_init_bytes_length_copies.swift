// SPDX-License-Identifier: Apache-2.0
// Unspecified (N2): whether the object sees a change of the source made after the call.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_bytes_length_copies(_ r: Recorder) {
    let src = UnsafeMutablePointer<UInt8>.allocate(capacity: 3)
    src.initialize(repeating: 1, count: 3)
    let n = NSData(bytes: src, length: 3)
    src[0] = 9
    r.record("bytes", Array(UnsafeRawBufferPointer(start: n.bytes, count: n.length)))
    src.deallocate()
}
