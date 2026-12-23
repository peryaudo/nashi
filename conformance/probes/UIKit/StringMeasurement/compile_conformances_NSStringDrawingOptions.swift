// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_conformances_NSStringDrawingOptions(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable>(_: T.Type) {}
    func requireSet<T: Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    require(NSStringDrawingOptions.self)
    requireSet(NSStringDrawingOptions.self)
    r.record("compiled", true)
}
