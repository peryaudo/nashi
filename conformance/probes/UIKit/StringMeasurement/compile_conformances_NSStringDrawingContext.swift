// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_conformances_NSStringDrawingContext(_ r: Recorder) {
    func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible>(_: T.Type) {}
    func requireObject<T: Equatable & Hashable & NSObjectProtocol>(_: T.Type) {}
    require(NSStringDrawingContext.self)
    requireObject(NSStringDrawingContext.self)
    r.record("compiled", true)
}
