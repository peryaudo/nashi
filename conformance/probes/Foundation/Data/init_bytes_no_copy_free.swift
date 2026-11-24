// SPDX-License-Identifier: Apache-2.0
// The deallocator .free with memory from malloc.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_free(_ r: Recorder) {
    let p = malloc(3)!
    p.storeBytes(of: 7, toByteOffset: 0, as: UInt8.self)
    p.storeBytes(of: 8, toByteOffset: 1, as: UInt8.self)
    p.storeBytes(of: 9, toByteOffset: 2, as: UInt8.self)
    let d = Data(bytesNoCopy: p, count: 3, deallocator: .free)
    r.record("bytes", Array(d))
}
