// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_type_UIGraphicsImageRenderer(_ r: Recorder) {
    let _: UIGraphicsImageRenderer.Type = UIGraphicsImageRenderer.self
    r.record("compiles", true)
}
