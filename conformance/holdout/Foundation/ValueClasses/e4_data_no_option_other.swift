// SPDX-License-Identifier: Apache-2.0
// E4: base64EncodedData() of 5 bytes against the UTF-8 bytes of the string.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_e4_data_no_option_other(_ r: Recorder) {
    let d = nsd([1, 2, 3, 4, 5])
    let data = d.base64EncodedData()
    r.record("equal", data == Data(d.base64EncodedString().utf8))
}
