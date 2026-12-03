// SPDX-License-Identifier: Apache-2.0
// T9: name of Thread.main: whether it is nil, and the string when it is not and holds no address.
import Foundation
import ProbeKit

func probe_Foundation_Threading_t9_name_main(_ r: Recorder) {
    let name = Thread.main.name
    r.record("is_nil", name == nil)
    r.record("name", name.map { $0.contains("0x") ? "<contains 0x>" : $0 })
}
