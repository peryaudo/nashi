// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRendererFormat_init_for(_ r: Recorder) {
    let call: (UITraitCollection) -> UIGraphicsImageRendererFormat = { UIGraphicsImageRendererFormat(for: $0) }
    _ = call
    r.record("compiles", true)
}
