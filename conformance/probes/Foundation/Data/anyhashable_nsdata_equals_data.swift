// SPDX-License-Identifier: Apache-2.0
// Unspecified (N14): whether an NSData and a Data with the same three bytes are equal as AnyHashable.
import Foundation
import ProbeKit

func probe_Foundation_Data_anyhashable_nsdata_equals_data(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3] as [UInt8], length: 3)
    let d = Data([1, 2, 3])
    r.record("equal", AnyHashable(n) == AnyHashable(d))
}
