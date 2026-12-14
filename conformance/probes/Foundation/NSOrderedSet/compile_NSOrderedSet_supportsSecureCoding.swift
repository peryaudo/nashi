// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_supportsSecureCoding(_ r: Recorder) {
    let supportsSecureCoding: (NSOrderedSet.Type) -> Bool = { $0.supportsSecureCoding }
    let supportsMutableSecureCoding: (NSMutableOrderedSet.Type) -> Bool = { $0.supportsSecureCoding }
    _ = (supportsSecureCoding, supportsMutableSecureCoding)
    r.record("compiled", true)
}
