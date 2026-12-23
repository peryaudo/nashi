// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransaction_compile_type_CATransaction(_ r: Recorder) {
    func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Hashable & NSObjectProtocol>(_: T.Type) {}
    require(CATransaction.self)
    r.record("compiled", true)
}
