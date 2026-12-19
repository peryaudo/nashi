// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_Range_extended(_ r: Recorder) {
    let _: UIGraphicsImageRendererFormat.Range = .extended
    r.record("compiles", true)
}
