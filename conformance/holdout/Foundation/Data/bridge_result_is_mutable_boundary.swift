// SPDX-License-Identifier: Apache-2.0
// Unspecified (N6): whether a Data converted to NSData is an NSMutableData, for 14 and for 15 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_result_is_mutable_boundary(_ r: Recorder) {
    let a: AnyObject = Data(repeating: 1, count: 14) as NSData
    let b: AnyObject = Data(repeating: 1, count: 15) as NSData
    r.record("count14IsMutable", a is NSMutableData)
    r.record("count15IsMutable", b is NSMutableData)
}
