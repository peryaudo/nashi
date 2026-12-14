// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_init_path(_ r: Recorder) {
    let _: (String) -> Bundle? = { Bundle(path: $0) }
    r.record("compiles", true)
}
