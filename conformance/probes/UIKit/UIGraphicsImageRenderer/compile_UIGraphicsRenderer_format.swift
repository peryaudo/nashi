// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_format(_ r: Recorder) {
    let call: (UIGraphicsRenderer) -> UIGraphicsRendererFormat = { $0.format }
    _ = call
    r.record("compiles", true)
}
