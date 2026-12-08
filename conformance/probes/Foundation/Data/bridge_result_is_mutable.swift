// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether a Data converted to NSData is an NSMutableData, for 3 and for 100 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_result_is_mutable(_ r: Recorder) {
    let small: AnyObject = Data([1, 2, 3]) as NSData
    let large: AnyObject = Data(repeating: 1, count: 100) as NSData
    r.record("smallIsMutable", small is NSMutableData)
    r.record("largeIsMutable", large is NSMutableData)
}
