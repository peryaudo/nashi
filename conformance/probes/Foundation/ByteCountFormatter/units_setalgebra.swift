// SPDX-License-Identifier: Apache-2.0
// Union, intersection, subtraction and membership of Units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_units_setalgebra(_ r: Recorder) {
    var set: ByteCountFormatter.Units = [.useKB, .useGB]
    r.record("containsKB", set.contains(.useKB))
    r.record("containsMB", set.contains(.useMB))
    r.record("union", set.union(.useMB).rawValue)
    r.record("intersection", set.intersection([.useGB, .useTB]).rawValue)
    r.record("symmetric", set.symmetricDifference([.useGB, .useTB]).rawValue)
    r.record("inserted", set.insert(.useBytes).inserted)
    set.remove(.useKB)
    r.record("after", set.rawValue)
    r.record("subset", set.isSubset(of: .useAll))
    r.record("updatedNew", set.update(with: .useMB)?.rawValue)
    r.record("updatedHeld", set.update(with: .useGB)?.rawValue)
    r.record("subtracted", set.subtracting(.useGB).rawValue)
    set.formIntersection([.useMB, .useEB])
    r.record("formed", set.rawValue)
}
