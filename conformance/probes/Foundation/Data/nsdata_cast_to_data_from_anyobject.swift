// SPDX-License-Identifier: Apache-2.0
// Unspecified (N14): an NSData held as AnyObject converted with as? Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_cast_to_data_from_anyobject(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let o: AnyObject = n
    let d = o as? Data
    r.record("isNil", d == nil)
    r.record("bytes", d.map { Array($0) })
}
