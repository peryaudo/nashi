// SPDX-License-Identifier: Apache-2.0
// P5: perform(_:) of a method that returns a new object.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func make() -> NSObject { NSObject() }
}

func probe_Foundation_NSObject_p5_perform_make(_ r: Recorder) {
    let o = Sub()
    let made = o.perform(#selector(Sub.make))?.takeUnretainedValue()
    r.record("made", (made as? NSObject)?.isKind(of: NSObject.self))
    r.record("is_not_receiver", made !== o)
}
