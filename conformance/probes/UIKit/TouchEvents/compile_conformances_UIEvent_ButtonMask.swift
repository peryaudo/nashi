// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_conformances_UIEvent_ButtonMask(_ r: Recorder) {
    func require<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SendableMetatype & SetAlgebra>(_: T.Type) {}
    require(UIEvent.ButtonMask.self)
    r.record("compiled", true)
}
