// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_builtInPlugInsURL(_ r: Recorder) {
    let _: (Bundle) -> URL? = { $0.builtInPlugInsURL }
    r.record("compiles", true)
}
