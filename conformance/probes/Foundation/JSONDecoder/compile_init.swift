// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_init(_ r: Recorder) {
    let make: () -> JSONDecoder = JSONDecoder.init
    _ = make
    r.record("compiled", true)
}
