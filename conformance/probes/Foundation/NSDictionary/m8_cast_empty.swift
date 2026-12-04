// SPDX-License-Identifier: Apache-2.0
// M8: an immutable dictionary from NSDictionary() cast with as AnyObject as? NSMutableDictionary: whether the cast succeeds.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_m8_cast_empty(_ r: Recorder) {
    let d: NSDictionary = NSDictionary()
    r.record("cast_succeeds", (d as AnyObject as? NSMutableDictionary) != nil)
}
