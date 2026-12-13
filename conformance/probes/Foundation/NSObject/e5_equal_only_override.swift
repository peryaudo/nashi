// SPDX-License-Identifier: Apache-2.0
// E5: a subclass overriding only isEqual to answer true for any instance.
import Foundation
import ProbeKit

private final class AlwaysEqual: NSObject {
    override func isEqual(_ object: Any?) -> Bool { object is AlwaysEqual }
}

func probe_Foundation_NSObject_e5_equal_only_override(_ r: Recorder) {
    let a = AlwaysEqual()
    let b = AlwaysEqual()
    r.record("op_eq", a == b)
    r.record("isEqual_plain", a.isEqual(NSObject()))
    r.record("hash_differs", a.hash != b.hash)
}
