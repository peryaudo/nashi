// SPDX-License-Identifier: Apache-2.0
// U4: whether the name PassthroughSubject resolves with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_PassthroughSubject(_ r: Recorder) {
    let type: Any.Type = PassthroughSubject<Int, Never>.self
    _ = type
    r.record("compiled", true)
}
