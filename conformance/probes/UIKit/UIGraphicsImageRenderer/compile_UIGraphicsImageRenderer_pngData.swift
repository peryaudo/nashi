// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_compile_UIGraphicsImageRenderer_pngData(_ r: Recorder) {
    let call: (UIGraphicsImageRenderer) -> Data = { $0.pngData(actions: { _ in }) }
    _ = call
    r.record("compiles", true)
}
