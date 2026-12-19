// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_conformances_UIImage(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol & Sendable>(_: T.Type) {}
    need(UIImage.self)
    r.record("compiles", true)
}
