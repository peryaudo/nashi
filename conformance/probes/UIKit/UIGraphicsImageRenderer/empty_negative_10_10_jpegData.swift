// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_empty_negative_10_10_jpegData(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: -10, height: 10), format: f)
    var count = 0
    let result = renderer.jpegData(withCompressionQuality: 0.5) { _ in count += 1 }
    r.record("calls", count)
    r.record("bytes", result.count)
}
