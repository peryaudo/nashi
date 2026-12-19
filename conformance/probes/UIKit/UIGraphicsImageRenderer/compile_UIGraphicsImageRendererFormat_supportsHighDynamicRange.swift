// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_supportsHighDynamicRange(_ r: Recorder) {
    let call: (UIGraphicsImageRendererFormat) -> Bool = { $0.supportsHighDynamicRange }
    _ = call
    r.record("compiles", true)
}
