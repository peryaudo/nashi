// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_image(_ r: Recorder) {
    let call: (UIGraphicsImageRenderer) -> UIImage = { $0.image(actions: { _ in }) }
    _ = call
    r.record("compiles", true)
}
