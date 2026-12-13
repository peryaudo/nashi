// SPDX-License-Identifier: Apache-2.0
// N5 with another signature: name inside a non-escaping call for a block with a parameter.
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n5_name_nonescaping_other(_ r: Recorder) {
    var t = 0
    func f(_ g: @convention(block) (Int) -> Void) -> String {
        withoutActuallyEscaping(g) { e in
            NSStringFromClass(type(of: unsafeBitCast(e, to: AnyObject.self)))
        }
    }
    r.record("name", f { t += $0 })
    r.record("t", t)
}
