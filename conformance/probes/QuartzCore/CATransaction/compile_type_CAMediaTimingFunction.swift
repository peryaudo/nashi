// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_type_CAMediaTimingFunction(_ r: Recorder) {
    func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Hashable & NSObjectProtocol>(_: T.Type) {}
    func requireCoding<T: NSCoding & NSSecureCoding>(_: T.Type) {}
    require(CAMediaTimingFunction.self)
    requireCoding(CAMediaTimingFunction.self)
    let _: (CAMediaTimingFunctionName) -> CAMediaTimingFunction = { CAMediaTimingFunction(name: $0) }
    let _: (Float, Float, Float, Float) -> CAMediaTimingFunction = {
        CAMediaTimingFunction(controlPoints: $0, $1, $2, $3)
    }
    let _: (NSCoder) -> CAMediaTimingFunction? = { CAMediaTimingFunction(coder: $0) }
    let _: (CAMediaTimingFunction, Int, UnsafeMutablePointer<Float>) -> Void = {
        $0.getControlPoint(at: $1, values: $2)
    }
    let _: (CAMediaTimingFunction, NSCoder) -> Void = { $0.encode(with: $1) }
    let _: Bool = CAMediaTimingFunction.supportsSecureCoding
    r.record("compiled", true)
}
