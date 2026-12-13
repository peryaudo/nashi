// SPDX-License-Identifier: Apache-2.0
// U4: whether the name ObservableObjectPublisher resolves with only Foundation imported.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_compile_name_ObservableObjectPublisher(_ r: Recorder) {
    let type: Any.Type = ObservableObjectPublisher.self
    _ = type
    r.record("compiled", true)
}
