// SPDX-License-Identifier: Apache-2.0
// P6: perform(_:) on a class object with new, through a cast.
import Foundation
import ProbeKit

private final class Sub: NSObject {}

func probe_Foundation_NSObject_p6_class_perform(_ r: Recorder) {
    guard let c = (Sub.self as AnyObject) as? NSObjectProtocol else {
        r.record("cast_succeeds", false)
        return
    }
    let made = c.perform(Selector("new"))?.takeUnretainedValue()
    r.record("made_is_sub", (made as? NSObject)?.isMember(of: Sub.self))
}
