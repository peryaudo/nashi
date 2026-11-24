// SPDX-License-Identifier: Apache-2.0
// init(bytesNoCopy:count:deallocator:) with .none reads the given memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_no_copy_none_reads(_ r: Recorder) {
    let p = UnsafeMutableRawPointer.allocate(byteCount: 4, alignment: 1)
    p.storeBytes(of: 0x04030201, as: UInt32.self)
    do {
        let d = Data(bytesNoCopy: p, count: 4, deallocator: .none)
        r.record("bytes", Array(d))
    }
    p.deallocate()
}
