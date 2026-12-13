// SPDX-License-Identifier: Apache-2.0
// U4: whether the protocol name Publisher resolves with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_Publisher(_ r: Recorder) {
    let type: Any.Type = (any Publisher).self
    _ = type
    r.record("compiled", true)
}
