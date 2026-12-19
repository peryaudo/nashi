// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_renderer_unbalanced_push(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    f.scale = 2
    f.opaque = false
    f.preferredRange = .standard
    let renderer = UIGraphicsImageRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: f)

    let old = UIGraphicsGetCurrentContext()
    let extra = CGContext(data: nil, width: 20, height: 12, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    var inner: CGContext?
    _ = renderer.image { c in
        inner = c.cgContext
        UIGraphicsPushContext(extra)
    }
    r.record("currentExtra", UIGraphicsGetCurrentContext() === extra)
    r.record("currentRenderer", UIGraphicsGetCurrentContext() === inner)
    r.record("restored", UIGraphicsGetCurrentContext() === old)
    if UIGraphicsGetCurrentContext() === extra { UIGraphicsPopContext() }
    if UIGraphicsGetCurrentContext() === inner, inner != nil { UIGraphicsPopContext() }
}
