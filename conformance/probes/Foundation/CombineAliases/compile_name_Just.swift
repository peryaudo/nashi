// SPDX-License-Identifier: Apache-2.0
// U4: whether the name Just resolves with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_Just(_ r: Recorder) {
    let type: Any.Type = Just<Int>.self
    _ = type
    r.record("compiled", true)
}
