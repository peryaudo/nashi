// SPDX-License-Identifier: Apache-2.0
// Unspecified (N5): whether copy() of an NSData made by init(bytes:length:) is the same object.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_copy_identity(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let c = n.copy() as AnyObject
    withExtendedLifetime((n, c)) {
        r.record("sameObject", c === n)
    }
}
