// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererContext_currentImage(_ r: Recorder) {
    let call: (UIGraphicsImageRendererContext) -> UIImage = { $0.currentImage }
    _ = call
    r.record("compiles", true)
}
