// SPDX-License-Identifier: Apache-2.0
// Set operations on other Units values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_units_algebra(_ r: Recorder) {
    var set: ByteCountFormatter.Units = [.useBytes, .useTB, .useZB]
    r.record("raw", set.rawValue)
    r.record("subset", set.isSubset(of: .useAll))
    r.record("subtracted", set.subtracting(.useZB).rawValue)
    r.record("updated", set.update(with: .usePB)?.rawValue)
    set.formIntersection([.usePB, .useEB])
    r.record("after", set.rawValue)
}
