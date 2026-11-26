// SPDX-License-Identifier: Apache-2.0
// Compile probe: Published.Publisher is a structure nested in Published.
import Combine
import ProbeKit

func probe_Combine_Published_compile_type_Published_Publisher(_ r: Recorder) {
    let type: Published<Int>.Publisher.Type = Published<Int>.Publisher.self
    let copy: (Published<String>.Publisher) -> Published<String>.Publisher = { publisher in
        let other = publisher
        return other
    }
    _ = (type, copy)

    r.record("compiles", true)
}
