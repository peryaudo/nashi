// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_conformances_UITapGestureRecognizer(_ r: Recorder) {
    func require<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol & Sendable & SendableMetatype>(_: T.Type) {}
    require(UITapGestureRecognizer.self)
    r.record("compiled", true)
}
