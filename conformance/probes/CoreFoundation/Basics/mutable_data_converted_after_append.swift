// SPDX-License-Identifier: Apache-2.0
// A CFData made from an NSMutableData after an append.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_mutable_data_converted_after_append(_ r: Recorder) {
    let mutable = NSMutableData(data: Data([9]))
    mutable.append(Data([8, 7]))
    let value = mutable as CFData
    let pointer: UnsafePointer<UInt8>? = CFDataGetBytePtr(value)
    withExtendedLifetime(value) {
        r.record("length", CFDataGetLength(value))
        r.record("bytes", pointer.map { Array(UnsafeBufferPointer(start: $0, count: 3)).map(Int.init) })
    }
}
