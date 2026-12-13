// SPDX-License-Identifier: Apache-2.0
// N5: class name of a capturing block read inside a non-escaping call.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n5_name_nonescaping(_ r: Recorder) {
    var n = 1
    func f(_ g: @convention(block) () -> Void) -> String {
        withoutActuallyEscaping(g) { e in
            NSStringFromClass(type(of: unsafeBitCast(e, to: AnyObject.self)))
        }
    }
    r.record("name", f { n += 1 })
    r.record("n", n)
}
