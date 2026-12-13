// SPDX-License-Identifier: Apache-2.0
// Unspecified (U43): equality and hash between a base instance and a subclass instance of equal indexes.
import Foundation
import ProbeKit

final class EqualitySub: NSIndexPath, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_subclass_equality_and_hash(_ r: Recorder) {
    for (label, values) in [("small", [1, 2]), ("large", [8192, -1])] {
        let base = NSIndexPath(indexes: values, length: values.count)
        let sub = EqualitySub(indexes: values, length: values.count)
        r.record(label + ".baseEqualsSub", base.isEqual(sub))
        r.record(label + ".subEqualsBase", sub.isEqual(base))
        r.record(label + ".operator", base == sub)
        r.record(label + ".hashesEqual", base.hash == sub.hash)
    }
}
