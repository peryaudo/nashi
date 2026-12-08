// SPDX-License-Identifier: Apache-2.0
// Unspecified (N2): whether the object init(bytes:length:) gives is an NSMutableData, for both classes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_class(_ r: Recorder) {
    let n: AnyObject = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let m: AnyObject = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    r.record("nsDataIsMutable", n is NSMutableData)
    r.record("nsMutableDataIsMutable", m is NSMutableData)
}
