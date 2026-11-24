// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_Behavior_rawValue(_ r: Recorder) {
    let path: KeyPath<DateFormatter.Behavior, UInt> = \DateFormatter.Behavior.rawValue
    _ = path
    r.record("compiled", true)
}
