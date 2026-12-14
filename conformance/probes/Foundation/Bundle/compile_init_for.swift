// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_init_for(_ r: Recorder) {
    let _: (AnyClass) -> Bundle = { Bundle(for: $0) }
    r.record("compiles", true)
}
