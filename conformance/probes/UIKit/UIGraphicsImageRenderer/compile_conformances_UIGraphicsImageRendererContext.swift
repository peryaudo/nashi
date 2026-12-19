// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conformances_UIGraphicsImageRendererContext(_ r: Recorder) {
    func need<T: CVarArg & CustomDebugStringConvertible & CustomStringConvertible & Equatable & Hashable & NSObjectProtocol>(_: T.Type) {}
    need(UIGraphicsImageRendererContext.self)
    r.record("compiles", true)
}
