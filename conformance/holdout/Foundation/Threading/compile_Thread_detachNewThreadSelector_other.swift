// SPDX-License-Identifier: Apache-2.0
// 
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_detachNewThreadSelector_other(_ r: Recorder) {
    let f = { (selector: Selector, target: Any, argument: Any?) -> Void in
        Thread.detachNewThreadSelector(selector, toTarget: target, with: argument)
    }
    _ = f
    r.record("compiled", true)
}
