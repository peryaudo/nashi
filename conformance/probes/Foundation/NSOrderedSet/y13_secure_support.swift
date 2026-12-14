// SPDX-License-Identifier: Apache-2.0
// Y13: NSSecureCoding support on the two ordered set classes.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_y13_secure_support(_ r: Recorder) {
    r.record("immutable", NSOrderedSet.supportsSecureCoding)
    r.record("mutable", NSMutableOrderedSet.supportsSecureCoding)
}
