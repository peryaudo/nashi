// SPDX-License-Identifier: Apache-2.0
// Y4: a class with copy(with:) but no NSCopying conformance.
import Foundation
import ProbeKit

private final class Undeclared: NSObject {
    var marker = 5
    @objc func copy(with zone: NSZone?) -> Any {
        let u = Undeclared()
        u.marker = marker + 1
        return u
    }
}

func probe_Foundation_NSObject_y4_undeclared_copy(_ r: Recorder) {
    let u = Undeclared()
    r.record("conforms", u.conforms(to: NSCopying.self))
    r.record("is_nscopying", (u as AnyObject) is NSCopying)
    r.record("responds_copyWithZone", u.responds(to: Selector("copyWithZone:")))
}
