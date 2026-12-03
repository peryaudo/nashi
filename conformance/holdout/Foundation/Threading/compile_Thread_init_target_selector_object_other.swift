// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_init_target_selector_object_other(_ r: Recorder) {
    let f: (NSObject, NSObject?) -> Thread = { target, argument in
        Thread(target: target, selector: Selector(("probeRun:")), object: argument)
    }
    _ = f
    r.record("compiled", true)
}
