// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conforms_UIGraphicsImageRendererContext_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(UIGraphicsImageRendererContext.self)
    r.record("compiles", true)
}
