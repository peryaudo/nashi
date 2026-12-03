// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_init_target_selector_object(_ r: Recorder) {
    let f: (Any, Selector, Any?) -> Thread = Thread.init(target:selector:object:)
    _ = f
    r.record("compiled", true)
}
