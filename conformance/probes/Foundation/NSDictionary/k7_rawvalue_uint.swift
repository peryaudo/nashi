// SPDX-License-Identifier: Apache-2.0
// K7: whether the rawValue of NSEnumerationOptions and NSSortOptions is accepted as UInt.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k7_rawvalue_uint(_ r: Recorder) {
    let a: UInt = NSEnumerationOptions.concurrent.rawValue
    let b: UInt = NSSortOptions.stable.rawValue
    _ = (a, b)
    r.record("compiled", true)
}
