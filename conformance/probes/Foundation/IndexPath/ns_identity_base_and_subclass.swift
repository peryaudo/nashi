// SPDX-License-Identifier: Apache-2.0
// Unspecified (U37): whether a subclass instance is shared with an equal base or subclass instance.
import Foundation
import ProbeKit

final class IdentitySub: NSIndexPath, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_identity_base_and_subclass(_ r: Recorder) {
    let values = [1, 2]
    let base = NSIndexPath(indexes: values, length: 2)
    let one = IdentitySub(indexes: values, length: 2)
    let two = IdentitySub(indexes: values, length: 2)
    let laterBase = NSIndexPath(indexes: values, length: 2)
    withExtendedLifetime((base, one, two, laterBase)) {
        r.record("baseAndSub", (base as AnyObject) === (one as AnyObject))
        r.record("subAndSub", one === two)
        r.record("laterBaseAndSub", (laterBase as AnyObject) === (one as AnyObject))
        r.record("baseAndLaterBase", base === laterBase)
        r.record("equal", base.isEqual(one))
        r.record("oneIsSubclass", type(of: one) == IdentitySub.self)
    }
}
