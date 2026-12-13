// SPDX-License-Identifier: Apache-2.0
// Y3: a copy(with:) that returns self makes copy() the same object.
import Foundation
import ProbeKit

private final class Frozen: NSObject, NSCopying {
    func copy(with zone: NSZone? = nil) -> Any { self }
}

func probe_Foundation_NSObject_y3_frozen_copy(_ r: Recorder) {
    let f = Frozen()
    r.record("same", f.copy() as AnyObject === f)
}
