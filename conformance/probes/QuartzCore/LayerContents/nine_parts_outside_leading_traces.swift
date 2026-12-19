// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import UIKit
import ProbeKit

@MainActor
func probe_QuartzCore_LayerContents_nine_parts_outside_leading_traces(_ r: Recorder) {
    let width = 32
    let height = 32
    // Each column has a distinct red component and each row a distinct green.
    // Adjacent pixels have markedly different values even near the center.
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            bytes.append(contentsOf: [UInt8(x * 73 % 256), UInt8(y * 101 % 256), 64, 255])
        }
    }
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    let image = CGImage(width: width, height: height, bitsPerComponent: 8,
                        bitsPerPixel: 32, bytesPerRow: width * 4,
                        space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: true,
                        intent: .defaultIntent)!
    let layer = CALayer()
    layer.bounds = CGRect(x: 0, y: 0, width: 96, height: 80)
    layer.contentsScale = 1
    layer.contents = image
    layer.contentsCenter = CGRect(x: -0.5, y: -0.5, width: 1, height: 1)
    let context = CGContext(data: nil, width: 96, height: 80, bitsPerComponent: 8,
                            bytesPerRow: 96 * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.clear(layer.bounds)
    context.translateBy(x: 0, y: CGFloat(context.height))
    context.scaleBy(x: 1, y: -1)
    context.interpolationQuality = .none
    layer.render(in: context)
    let data = context.data!.assumingMemoryBound(to: UInt8.self)
    func sample(_ x: Int, _ y: Int) -> [Double] {
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(data[offset + $0]) / 255 }
    }
    // Deliberately record the entire center traces, including transitions,
    // to identify the exact interval and the pixels supplying its color.
    r.record("horizontal", (0..<96).map { sample($0, 40) }, as: .sample)
    r.record("vertical", (0..<80).map { sample(48, $0) }, as: .sample)
    // Also trace through the side expected to contain the unscaled outer cells,
    // so a clear center line cannot conceal the boundary on the other axis.
    r.record("horizontalOuter", (0..<96).map { sample($0, 72) }, as: .sample)
    r.record("verticalOuter", (0..<80).map { sample(88, $0) }, as: .sample)
    withExtendedLifetime(context) {}
}
