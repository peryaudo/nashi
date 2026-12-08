// SPDX-License-Identifier: Apache-2.0
// Unspecified (N14): whether an NSData and a Data with the same 100 bytes are equal as AnyHashable.
import Foundation
import ProbeKit

func probe_Foundation_Data_anyhashable_nsdata_equals_data_large(_ r: Recorder) {
    let a = [UInt8](repeating: 6, count: 100)
    let n = NSData(bytes: a, length: 100)
    let d = Data(a)
    r.record("equal", AnyHashable(n) == AnyHashable(d))
}
