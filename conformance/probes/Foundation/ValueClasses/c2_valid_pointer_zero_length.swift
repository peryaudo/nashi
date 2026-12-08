// SPDX-License-Identifier: Apache-2.0
// C2: NSData(bytes:length:) with a valid pointer and length 0: length.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c2_valid_pointer_zero_length(_ r: Recorder) {
    let src: [UInt8] = [9, 8, 7]
    let d = src.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: 0) }
    r.record("length", d.length)
}
