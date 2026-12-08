// SPDX-License-Identifier: Apache-2.0
// C3: NSData() against the data of init(bytes:length:) with length 0, both ways.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c3_empty_equal_other(_ r: Recorder) {
    let src: [UInt8] = [1]
    let a = NSData()
    let b = src.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: 0) }
    r.record("data_equal_mutable", a.isEqual(b))
    r.record("mutable_equal_data", b.isEqual(a))
}
