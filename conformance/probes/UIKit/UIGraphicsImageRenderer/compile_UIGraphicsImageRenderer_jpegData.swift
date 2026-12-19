// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_jpegData(_ r: Recorder) {
    let call: (UIGraphicsImageRenderer, CGFloat) -> Data = { $0.jpegData(withCompressionQuality: $1, actions: { _ in }) }
    _ = call
    r.record("compiles", true)
}
