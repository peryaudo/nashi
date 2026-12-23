// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_nutmeg_plover_twisting_recipes(_ r: Recorder) {
    for name in ["scale", "rotateX", "translateZ", "Scale", ""] {
        let function = CAValueFunction(name: CAValueFunctionName(rawValue: name))
        r.record("name_" + name, function?.name.rawValue ?? "nil")
    }
    let a = CABasicAnimation(keyPath: "transform")
    a.valueFunction = CAValueFunction(name: .translateX)
    r.record("assigned", a.valueFunction?.name.rawValue ?? "nil")
    r.record("equalToFresh", a.valueFunction == CAValueFunction(name: .translateX))
}
