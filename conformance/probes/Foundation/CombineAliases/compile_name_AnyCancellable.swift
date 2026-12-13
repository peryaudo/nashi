// SPDX-License-Identifier: Apache-2.0
// U4: whether the name AnyCancellable resolves with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_AnyCancellable(_ r: Recorder) {
    let type: Any.Type = AnyCancellable.self
    _ = type
    r.record("compiled", true)
}
