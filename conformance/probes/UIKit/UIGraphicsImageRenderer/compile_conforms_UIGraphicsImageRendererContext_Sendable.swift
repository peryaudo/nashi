// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conforms_UIGraphicsImageRendererContext_Sendable(_ r: Recorder) {
    let _: UIGraphicsRendererContext.Type = UIGraphicsImageRendererContext.self
    r.record("compiles", true)
}
