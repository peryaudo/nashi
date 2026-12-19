// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_type_UIGraphicsRendererContext(_ r: Recorder) {
    let _: UIGraphicsRendererContext.Type = UIGraphicsRendererContext.self
    r.record("compiles", true)
}
