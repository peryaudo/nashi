// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_value_function_identity_and_unknown(_ r: Recorder) {
    let unknown = CAValueFunction(name: CAValueFunctionName(rawValue: "shear"))
    r.record("unknownIsNil", unknown == nil)
    r.record("unknownName", unknown?.name.rawValue ?? "nil")
    let a = CAValueFunction(name: .translateY)
    let b = CAValueFunction(name: .translateY)
    r.record("sameInstance", a === b)
    r.record("equal", a == b)
}
