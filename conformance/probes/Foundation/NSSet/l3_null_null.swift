// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNull(), asked with NSNull().
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_null_null(_ r: Recorder) {
    let s = NSSet(array: [NSNull()])
    r.record("contains", s.contains(NSNull()))
}
