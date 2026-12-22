// SPDX-License-Identifier: Apache-2.0
// U6: whether the pointer of empty data is nil.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_byte_pointer_of_empty(_ r: Recorder) {
    let values: [(String, CFData)] = [("data", Data() as CFData), ("nsdata", NSData() as CFData), ("mutable", NSMutableData() as CFData)]
    for (key, value) in values {
        let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
        r.record(key + "_nil", pointer == nil)
    }
}
