// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_type_UIGraphicsRenderer(_ r: Recorder) {
    let _: UIGraphicsRenderer.Type = UIGraphicsRenderer.self
    r.record("compiles", true)
}
