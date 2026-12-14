// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_init_url(_ r: Recorder) {
    let _: (URL) -> Bundle? = { Bundle(url: $0) }
    r.record("compiles", true)
}
