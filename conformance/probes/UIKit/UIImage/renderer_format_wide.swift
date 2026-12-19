// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_renderer_format_wide(_ r: Recorder) {
    let stride = 40*64/8
    let provider = CGDataProvider(data: Data(repeating: 127,count: stride*24) as CFData)!
    guard let cg = CGImage(width: 40,height: 24,bitsPerComponent: 16,bitsPerPixel: 64,bytesPerRow: stride,
                            space: CGColorSpace(name: CGColorSpace.displayP3)!,bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                            provider: provider,decode: nil,shouldInterpolate: false,intent: .defaultIntent) else {
        r.record("created", false)
        return
    }
    for scale: CGFloat in [1,2] {
        let image = UIImage(cgImage: cg,scale: scale,orientation: .up)
        let f = image.imageRendererFormat
        r.record("format_\(scale)", [Double(f.scale),f.opaque ? 1 : 0,Double(f.preferredRange.rawValue),Double(f.bounds.width),Double(f.bounds.height)])
        r.record("same_\(scale)", f === image.imageRendererFormat)
    }
}
