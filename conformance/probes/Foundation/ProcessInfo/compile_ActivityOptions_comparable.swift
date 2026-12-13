// SPDX-License-Identifier: Apache-2.0
// K6: whether ProcessInfo.ActivityOptions conforms to Comparable (dynamic check, compiles either way).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_compile_ActivityOptions_comparable(_ r: Recorder) {
    let type: Any.Type = ProcessInfo.ActivityOptions.self
    r.record("conforms", type is any Comparable.Type)
}
