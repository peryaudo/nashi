// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_rectangular_fill_centered_transition(_ r: Recorder) {
    func render(_ extent: CGFloat, clip: Bool) -> [[Double]] {
        let layer = CALayer()
        layer.bounds = CGRect(x: -extent / 2, y: 8, width: extent, height: 32)
        if clip {
            layer.masksToBounds = true
            let child = CALayer()
            child.frame = CGRect(x: 0, y: 0, width: 64, height: 64)
            child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
            layer.addSublayer(child)
        } else {
            layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        }

        let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8,
                                bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
        layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        let points = [(32, 24), (12, 12), (48, 36), (4, 24), (32, 4), (32, 48)]
        let samples = points.map { x, y in
            let offset = (63 - y) * context.bytesPerRow + x * 4
            return (0..<4).map { Double(data[offset + $0]) / 255 }
        }
        return withExtendedLifetime(context) { samples }
    }

    func drawsCenter(_ value: Double) -> Bool {
        render(CGFloat(value), clip: false)[0][3] > 0
    }

    // All rectangles intersect the viewport throughout this sweep. Probe the
    // background and a mask of identical geometry separately.
    var bracket: (Double, Double)?
    var previous: Double?
    var previousDraws = false
    for exponent in 24...33 {
        let extent = Double(UInt64(1) << exponent)
        let samples = render(CGFloat(extent), clip: false)
        let draws = samples[0][3] > 0
        r.record("extent_power_\(exponent)", extent)
        r.record("background_power_\(exponent)", samples, as: .sample)
        r.record("clip_power_\(exponent)", render(CGFloat(extent), clip: true), as: .sample)
        if bracket == nil, let previous, previousDraws && !draws {
            bracket = (previous, extent)
        }
        previous = extent
        previousDraws = draws
    }

    r.record("bracket_found", bracket != nil)
    guard let bracket else { return }
    var low = bracket.0.bitPattern
    var high = bracket.1.bitPattern
    for _ in 0..<64 {
        if high - low <= 1 { break }
        let middle = low + (high - low) / 2
        if drawsCenter(Double(bitPattern: middle)) {
            low = middle
        } else {
            high = middle
        }
    }
    r.record("last_drawn_bits", String(low, radix: 16))
    r.record("first_absent_bits", String(high, radix: 16))
    let lastDrawn = Double(bitPattern: low)
    let firstAbsent = Double(bitPattern: high)
    let extents = [lastDrawn.nextDown, lastDrawn, firstAbsent, firstAbsent.nextUp]
    for (index, extent) in extents.enumerated() {
        r.record("extent_\(index)", extent)
        r.record("extent_bits_\(index)", String(extent.bitPattern, radix: 16))
        r.record("background_\(index)", render(CGFloat(extent), clip: false), as: .sample)
        r.record("clip_\(index)", render(CGFloat(extent), clip: true), as: .sample)
    }
}
