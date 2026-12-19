// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_plain_context_stack(_ r: Recorder) {
    func state(_ c: CGContext) -> [String: Any] {
        let t = c.ctm
        let u = c.userSpaceToDeviceSpaceTransform
        return ["ctm": [t.a,t.b,t.c,t.d,t.tx,t.ty], "device": [u.a,u.b,u.c,u.d,u.tx,u.ty],
                "clip": c.boundingBoxOfClipPath, "empty": c.isPathEmpty, "interpolation": c.interpolationQuality.rawValue,
                "width": c.width, "height": c.height, "bits": [c.bitsPerComponent,c.bitsPerPixel],
                "row": c.bytesPerRow, "alpha": c.alphaInfo.rawValue, "bitmap": c.bitmapInfo.rawValue,
                "space": (c.colorSpace?.name as String?) as Any]
    }

    let old = UIGraphicsGetCurrentContext()
    r.record("initialImage", UIGraphicsGetImageFromCurrentImageContext() != nil)
    UIGraphicsBeginImageContextWithOptions(CGSize(width: 20, height: 12), false, 1)
    let outer = UIGraphicsGetCurrentContext()
    let plain = CGContext(data: nil, width: 24, height: 16, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    UIGraphicsPushContext(plain)
    r.record("plainImage", UIGraphicsGetImageFromCurrentImageContext() != nil)
    UIGraphicsEndImageContext()
    r.record("afterEnd", UIGraphicsGetCurrentContext() === plain)
    if UIGraphicsGetCurrentContext() === plain { UIGraphicsPopContext() }
    if UIGraphicsGetCurrentContext() === outer { UIGraphicsEndImageContext() }
    r.record("restored", UIGraphicsGetCurrentContext() === old)
}
