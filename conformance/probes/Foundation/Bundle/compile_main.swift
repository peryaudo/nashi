// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_main(_ r: Recorder) {
    let _: () -> Bundle = { Bundle.main }
    r.record("compiles", true)
}
