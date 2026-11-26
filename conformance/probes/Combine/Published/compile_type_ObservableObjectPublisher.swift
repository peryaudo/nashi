// SPDX-License-Identifier: Apache-2.0
// Compile probe: ObservableObjectPublisher is a class.
import Combine
import ProbeKit

func probe_Combine_Published_compile_type_ObservableObjectPublisher(_ r: Recorder) {
    let type: AnyObject.Type = ObservableObjectPublisher.self
    let same: (ObservableObjectPublisher, ObservableObjectPublisher) -> Bool = { $0 === $1 }
    _ = (type, same)

    r.record("compiles", true)
}
