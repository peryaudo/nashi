// SPDX-License-Identifier: Apache-2.0
// Normal: length of an NSData of 1000 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_length_large(_ r: Recorder) {
    let a = [UInt8](repeating: 7, count: 1000)
    let n = NSData(bytes: a, length: 1000)
    r.record("length", n.length)
}
