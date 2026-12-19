// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_conformances_UIRectCorner(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SetAlgebra>(_: T.Type) {}
    need(UIRectCorner.self)
    r.record("compiles", true)
}
