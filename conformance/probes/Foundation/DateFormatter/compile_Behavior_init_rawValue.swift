// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_Behavior_init_rawValue(_ r: Recorder) {
    let make: (UInt) -> DateFormatter.Behavior? = DateFormatter.Behavior.init(rawValue:)
    _ = make
    r.record("compiled", true)
}
