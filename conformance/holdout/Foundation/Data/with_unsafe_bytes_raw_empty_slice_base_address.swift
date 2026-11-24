// SPDX-License-Identifier: Apache-2.0
// Whether the raw buffer of an empty slice of a buffer with bytes has a base address.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_empty_slice_base_address(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let info: [Bool] = d[2..<2].withUnsafeBytes { (b: UnsafeRawBufferPointer) in [b.baseAddress == nil, b.isEmpty] }
    r.record("baseAddressIsNil", info[0])
    r.record("isEmpty", info[1])
}
