// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_animated_rendering_mode_copy(_ r: Recorder) {
    func make(_ w: Int, _ h: Int, scale: CGFloat = 1, interpolate: Bool = false,
              _ color: (Int, Int) -> [UInt8]) -> UIImage {
        var bytes: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w { bytes += color(x, y) }
        }
        let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                         bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                         provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                         shouldInterpolate: interpolate, intent: .defaultIntent)!
        return UIImage(cgImage: cg, scale: scale, orientation: .up)
    }
    let a = make(8, 4) { x, _ in x < 4 ? [255, 0, 0, 255] : [0, 255, 0, 255] }
    let other = make(8, 4) { _, _ in [0, 0, 255, 255] }
    let tall = make(6, 10) { _, _ in [255, 255, 0, 255] }
    let dense = make(16, 12, scale: 2) { _, _ in [0, 255, 255, 255] }
    let template = a.withRenderingMode(.alwaysTemplate)
    let original = other.withRenderingMode(.alwaysOriginal)
    let frames = [a, original]
    guard let image = UIImage.animatedImage(with: frames, duration: 0.5) else {
        r.record("nil", true)
        return
    }
    for mode: UIImage.RenderingMode in [.alwaysTemplate, .alwaysOriginal, .automatic] {
        let copy = image.withRenderingMode(mode)
        let key = String(mode.rawValue)
        r.record(key + "_mode", copy.renderingMode.rawValue)
        r.record(key + "_count", copy.images?.count ?? -1)
        r.record(key + "_duration", copy.duration)
        r.record(key + "_frameModes", copy.images?.map { $0.renderingMode.rawValue } ?? [])
        r.record(key + "_sameFrames", copy.images?.enumerated().map { $0.element === frames[$0.offset] } ?? [])
    }
}
