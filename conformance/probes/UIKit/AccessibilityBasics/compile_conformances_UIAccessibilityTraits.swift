// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_compile_conformances_UIAccessibilityTraits(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & Hashable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    require(UIAccessibilityTraits.self)
    r.record("compiled", true)
}
