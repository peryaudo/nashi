// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_compile_allowsJSON5(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<JSONDecoder, Bool> = \JSONDecoder.allowsJSON5
    _ = path
    r.record("compiled", true)
}
