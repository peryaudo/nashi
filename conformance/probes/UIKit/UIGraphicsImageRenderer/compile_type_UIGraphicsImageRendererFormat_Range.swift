// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_type_UIGraphicsImageRendererFormat_Range(_ r: Recorder) {
    let _: UIGraphicsImageRendererFormat.Range.Type = UIGraphicsImageRendererFormat.Range.self
    r.record("compiles", true)
}
