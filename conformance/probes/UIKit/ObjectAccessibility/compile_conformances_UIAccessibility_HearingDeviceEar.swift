// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_conformances_UIAccessibility_HearingDeviceEar(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    require(UIAccessibility.HearingDeviceEar.self)
    r.record("compiled", true)
}
