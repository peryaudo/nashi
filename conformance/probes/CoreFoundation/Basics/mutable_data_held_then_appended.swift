// SPDX-License-Identifier: Apache-2.0
// U8: a CFData made from an NSMutableData, read before and after an append.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_mutable_data_held_then_appended(_ r: Recorder) {
    let mutable = NSMutableData(data: Data([1, 2, 3]))
    let value = mutable as CFData
    func read(_ key: String) {
        let length = CFDataGetLength(value)
        let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
        withExtendedLifetime(value) {
            r.record(key + "_length", length)
            r.record(key + "_bytes", pointer.map { Array(UnsafeBufferPointer(start: $0, count: length)).map(Int.init) })
        }
    }
    read("before")
    mutable.append(Data([4, 5]))
    read("after")
}
