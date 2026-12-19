// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conforms_UIGraphicsImageRendererFormat_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(UIGraphicsImageRendererFormat.self)
    r.record("compiles", true)
}
