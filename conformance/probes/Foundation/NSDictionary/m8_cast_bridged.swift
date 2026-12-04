// SPDX-License-Identifier: Apache-2.0
// M8: an immutable dictionary from a bridged Swift dictionary cast with as AnyObject as? NSMutableDictionary: whether the cast succeeds.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_m8_cast_bridged(_ r: Recorder) {
    let d: NSDictionary = (["a": 1] as [String: Int]) as NSDictionary
    r.record("cast_succeeds", (d as AnyObject as? NSMutableDictionary) != nil)
}
