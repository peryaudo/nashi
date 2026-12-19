// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conformances_UIGraphicsImageRendererFormat(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSCopying & NSObjectProtocol>(_: T.Type) {}
    need(UIGraphicsImageRendererFormat.self)
    r.record("compiles", true)
}
