// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_value_function_names(_ r: Recorder) {
    let names: [CAValueFunctionName] = [.rotateX, .rotateY, .rotateZ, .scale, .scaleX, .scaleY,
        .scaleZ, .translate, .translateX, .translateY, .translateZ]
    r.record("raw", names.map { $0.rawValue })
    r.record("rebuilt", names.map { CAValueFunctionName(rawValue: $0.rawValue) == $0 })
    r.record("names", names.map { CAValueFunction(name: $0)?.name.rawValue ?? "nil" })
}
