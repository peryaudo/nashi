// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_enum_raw_values_typed(_ r: Recorder) {
    let style: UInt = NumberFormatter.Style.decimal.rawValue
    let behavior: UInt = NumberFormatter.Behavior.default.rawValue
    let position: UInt = NumberFormatter.PadPosition.afterPrefix.rawValue
    let mode: UInt = NumberFormatter.RoundingMode.halfEven.rawValue
    _ = (style, behavior, position, mode)
    r.record("compiled", true)
}
