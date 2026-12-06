// SPDX-License-Identifier: Apache-2.0
// 
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_detachNewThreadSelector(_ r: Recorder) {
    let f: (Selector, Any, Any?) -> Void = Thread.detachNewThreadSelector(_:toTarget:with:)
    _ = f
    r.record("compiled", true)
}
