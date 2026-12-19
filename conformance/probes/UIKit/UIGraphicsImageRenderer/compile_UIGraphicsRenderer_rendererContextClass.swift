// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsRenderer_rendererContextClass(_ r: Recorder) {
    let call: () -> AnyClass = { UIGraphicsRenderer.rendererContextClass() }
    _ = call
    r.record("compiles", true)
}
