// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_extreme_radius_transition(_ r: Recorder) {
    func render(_ radius: CGFloat, scaled: Bool, shifted: Bool, wide: Bool, clip: Bool, background: Bool) -> [[Double]] {
        let layer = CALayer()
        let origin: CGFloat = shifted ? radius / 8 : 0
        layer.bounds = CGRect(x: origin - 20, y: -20, width: wide ? 80 : 40, height: 40)
        layer.cornerRadius = radius
        if background {
            layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        } else {
            layer.masksToBounds = clip
            let child = CALayer()
            let extent: CGFloat = scaled ? radius * 4 : 64
            child.frame = CGRect(x: origin - extent, y: -extent, width: extent * 2, height: extent * 2)
            child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
            layer.addSublayer(child)
        }

        let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8,
                                bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
        context.translateBy(x: 32, y: 32)
        let scale: CGFloat = scaled ? 16 / radius : 1
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -origin, y: 0)
        layer.render(in: context)
        let data = context.data!.assumingMemoryBound(to: UInt8.self)
        let points = [(32, 32), (8, 32), (56, 32), (32, 8), (32, 56),
                      (20, 20), (44, 20), (20, 44), (44, 44), (8, 8), (56, 56)]
        let samples = points.map { x, y in
            let offset = (63 - y) * context.bytesPerRow + x * 4
            return (0..<4).map { Double(data[offset + $0]) / 255 }
        }
        return withExtendedLifetime(context) { samples }
    }

    func drawsCenter(_ value: Double) -> Bool {
        let samples = render(CGFloat(value), scaled: false, shifted: false, wide: false,
                             clip: false, background: true)
        return samples[0][3] > 0
    }

    // Find the first sampled adjacent powers with a change from drawn to absent.
    // Refine that bracket in the positive Double representation, with a fixed
    // iteration bound. This measures a local transition without assuming that
    // coverage is monotone throughout the entire domain.
    var bracket: (Double, Double)?
    var previous = Double(UInt64(1) << 27)
    var previousDraws = drawsCenter(previous)
    for exponent in 28...40 {
        let current = Double(UInt64(1) << exponent)
        let currentDraws = drawsCenter(current)
        if previousDraws && !currentDraws {
            bracket = (previous, current)
            break
        }
        previous = current
        previousDraws = currentDraws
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
    let lastDrawn = Double(bitPattern: low)
    let firstAbsent = Double(bitPattern: high)
    // Decimal values and exact hexadecimal bit patterns distinguish adjacent
    // representable radii even when the recorder rounds decimal values.
    r.record("last_drawn_bits", String(low, radix: 16))
    r.record("first_absent_bits", String(high, radix: 16))
    let nearFloat = Float(firstAbsent)
    let floatCenter = Double(nearFloat)
    let lowerMidpoint = (Double(nearFloat.nextDown) + floatCenter) / 2
    let upperMidpoint = (floatCenter + Double(nearFloat.nextUp)) / 2
    let radii = [lastDrawn.nextDown, lastDrawn, firstAbsent, firstAbsent.nextUp,
                 Double(nearFloat.nextDown), lowerMidpoint.nextDown, lowerMidpoint, lowerMidpoint.nextUp,
                 floatCenter, upperMidpoint.nextDown, upperMidpoint, upperMidpoint.nextUp,
                 Double(nearFloat.nextUp)]
    for (index, radius) in radii.enumerated() {
        r.record("radius_\(index)", radius)
        r.record("background_\(index)", render(CGFloat(radius), scaled: false, shifted: false,
                                                  wide: false, clip: false, background: true), as: .sample)
        r.record("unscaled_clip_\(index)", render(CGFloat(radius), scaled: false, shifted: false,
                                                     wide: false, clip: true, background: false), as: .sample)
        r.record("clip_\(index)", render(CGFloat(radius), scaled: true, shifted: false,
                                            wide: false, clip: true, background: false), as: .sample)
        r.record("unmasked_\(index)", render(CGFloat(radius), scaled: true, shifted: false,
                                                wide: false, clip: false, background: false), as: .sample)
    }
}
