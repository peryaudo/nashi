// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAValueFunctionName(_ r: Recorder) {
    func require<T: Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) {}
    require(CAValueFunctionName.self)
    let _: (String) -> CAValueFunctionName = { CAValueFunctionName(rawValue: $0) }
    let _: [CAValueFunctionName] = [.rotateX, .rotateY, .rotateZ, .scale, .scaleX, .scaleY, .scaleZ, .translate, .translateX, .translateY, .translateZ]
    let _: (CAValueFunctionName) -> String = { $0.rawValue }
    r.record("compiled", true)
}
