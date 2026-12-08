// SPDX-License-Identifier: Apache-2.0
// Normal: NSData(bytes:length:) of four bytes holds them.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_bytes_length_basic(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3, 4] as [UInt8], length: 4)
    r.record("length", n.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: n.bytes, count: n.length)))
}
