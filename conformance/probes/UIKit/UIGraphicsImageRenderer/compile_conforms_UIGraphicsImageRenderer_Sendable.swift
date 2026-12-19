// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_conforms_UIGraphicsImageRenderer_Sendable(_ r: Recorder) {
    let _: UIGraphicsRenderer.Type = UIGraphicsImageRenderer.self
    r.record("compiles", true)
}
