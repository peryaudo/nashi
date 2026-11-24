// SPDX-License-Identifier: Apache-2.0
// ReferenceConvertible: an NSData cast to Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_from_nsdata(_ r: Recorder) {
    let n = NSData(bytes: [7, 8] as [UInt8], length: 2)
    let d = n as Data
    r.record("bytes", Array(d))
}
