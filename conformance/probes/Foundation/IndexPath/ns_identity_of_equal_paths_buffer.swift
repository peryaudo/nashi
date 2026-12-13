// SPDX-License-Identifier: Apache-2.0
// whether equal paths built through an explicit buffer pointer are one shared object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_of_equal_paths_buffer(_ r: Recorder) {
    let values = [1, 2]
    let other = [1, 2]
    let x = values.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: 2) }
    let y = values.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: 2) }
    let z = other.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: 2) }
    r.record("sameBuffer", x === y)
    r.record("otherBuffer", x === z)
    r.record("equal", x.isEqual(y))
    let s1 = values.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: 1) }
    let s2 = values.withUnsafeBufferPointer { NSIndexPath(indexes: $0.baseAddress, length: 1) }
    r.record("lengthOne", s1 === s2)
}
