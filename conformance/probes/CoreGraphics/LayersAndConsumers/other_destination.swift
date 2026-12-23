// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_other_destination(_ r: Recorder) {
    func bitmap(_ width: Int, _ height: Int) -> CGContext {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func pixels(_ c: CGContext, _ points: [(Int, Int)]) -> [[Double]] {
        let bytes = c.data!.assumingMemoryBound(to: UInt8.self)
        return points.map { x, row in
            let offset = row * c.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
    }
    let source = bitmap(32, 32)
    let layer = CGLayer(source, size: CGSize(width: 8, height: 8), auxiliaryInfo: nil)!
    let c = layer.context!
    c.setFillColor(red: 1, green: 0.5, blue: 0, alpha: 1)
    c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
    let gray = CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    gray.draw(layer, at: .zero)
    let bytes = gray.data!.assumingMemoryBound(to: UInt8.self)
    r.record("gray", [[Double(bytes[12 * gray.bytesPerRow + 4]) / 255]], as: .sample)
    let scaled = bitmap(32, 32)
    scaled.scaleBy(x: 3, y: 3)
    scaled.draw(layer, at: .zero)
    r.record("scaled", pixels(scaled, [(4, 28), (22, 10), (26, 28), (4, 5)]), as: .sample)
    withExtendedLifetime((source, gray, scaled)) {}
}
