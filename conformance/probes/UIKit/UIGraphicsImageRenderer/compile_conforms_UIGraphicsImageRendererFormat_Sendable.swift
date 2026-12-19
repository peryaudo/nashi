// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conforms_UIGraphicsImageRendererFormat_Sendable(_ r: Recorder) {
    let _: UIGraphicsRendererFormat.Type = UIGraphicsImageRendererFormat.self
    r.record("compiles", true)
}
