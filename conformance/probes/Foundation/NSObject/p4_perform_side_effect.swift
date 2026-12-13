// SPDX-License-Identifier: Apache-2.0
// P4: perform(_:) of a method with no result runs it once.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    var count = 0
    @objc func touch() { count += 1 }
}

func probe_Foundation_NSObject_p4_perform_side_effect(_ r: Recorder) {
    let o = Sub()
    r.record("before", o.count)
    _ = o.perform(#selector(Sub.touch))
    r.record("after", o.count)
}
