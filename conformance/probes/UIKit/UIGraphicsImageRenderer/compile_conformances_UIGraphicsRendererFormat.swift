// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conformances_UIGraphicsRendererFormat(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSCopying & NSObjectProtocol>(_: T.Type) {}
    need(UIGraphicsRendererFormat.self)
    r.record("compiles", true)
}
