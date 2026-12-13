// SPDX-License-Identifier: Apache-2.0
// K2: perform(_:) called on a class.
import Foundation
import ProbeKit

private final class Sub: NSObject {}

func probe_Foundation_NSObject_k2_class_perform(_ r: Recorder) {
    let made = Sub.perform(Selector("new"))?.takeUnretainedValue()
    r.record("made_is_sub", (made as? NSObject)?.isMember(of: Sub.self))
}
