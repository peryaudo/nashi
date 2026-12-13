// SPDX-License-Identifier: Apache-2.0
// A Swift subclass of NSIndexPath overrides compare(_:); dispatch through a base-typed reference.
import Foundation
import ProbeKit

final class CmpOverrideSub: NSIndexPath, @unchecked Sendable {
    nonisolated(unsafe) static var calls = 0
    override func compare(_ other: IndexPath) -> ComparisonResult {
        CmpOverrideSub.calls += 1
        return .orderedSame
    }
}

func probe_Foundation_IndexPath_ns_subclass_compare_override(_ r: Recorder) {
    let sub = CmpOverrideSub(indexes: [1, 2], length: 2)
    let base: NSIndexPath = sub
    let result = base.compare([3, 4])
    r.record("viaBase", result.rawValue)
    r.record("calls", CmpOverrideSub.calls)
    r.record("direct", sub.compare([0]).rawValue)
    r.record("callsAfterDirect", CmpOverrideSub.calls)
    r.record("plainBase", NSIndexPath(indexes: [1, 2], length: 2).compare([3, 4]).rawValue)
}
