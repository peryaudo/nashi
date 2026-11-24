// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the raw buffer of an empty Data has a base address.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_empty_base_address(_ r: Recorder) {
    let d = Data()
    let info: [Bool] = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in [b.baseAddress == nil, b.isEmpty] }
    r.record("baseAddressIsNil", info[0])
    r.record("isEmpty", info[1])
}
