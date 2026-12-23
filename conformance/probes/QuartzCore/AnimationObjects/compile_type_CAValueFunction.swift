// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_compile_type_CAValueFunction(_ r: Recorder) {
    func require<T: NSCoding & NSSecureCoding & CVarArg & CustomDebugStringConvertible
        & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol>(_: T.Type) {}
    require(CAValueFunction.self)
    let _: (CAValueFunctionName) -> CAValueFunction? = { CAValueFunction(name: $0) }
    let _: (CAValueFunction) -> CAValueFunctionName = { $0.name }
    let _: (NSCoder) -> CAValueFunction? = { CAValueFunction(coder: $0) }
    let _: (CAValueFunction, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: Bool = CAValueFunction.supportsSecureCoding
    r.record("compiled", true)
}
