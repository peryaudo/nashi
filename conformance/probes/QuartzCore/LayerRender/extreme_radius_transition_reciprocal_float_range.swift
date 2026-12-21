// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_LayerRender_extreme_radius_transition_reciprocal_float_range(_ r: Recorder) {
    func render(_ radius: CGFloat, clip: Bool, background: Bool) -> [[Double]] {
        let layer = CALayer()
        let origin: CGFloat = 0
        let scale: CGFloat = 16 / radius
        layer.bounds = CGRect(x: origin - 20, y: -20, width: 40, height: 40)
        layer.cornerRadius = radius
        if background {
            layer.backgroundColor = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
        } else {
            layer.masksToBounds = clip
            let child = CALayer()
            // Cover the same finite viewport regardless of the context scale.
            let extent = max(64, 64 / scale)
            child.frame = CGRect(x: origin - extent, y: -extent, width: extent * 2, height: extent * 2)
            child.backgroundColor = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
            layer.addSublayer(child)
        }

        let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8,
                                bytesPerRow: 256, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
        context.translateBy(x: 32, y: 32)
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
        render(CGFloat(value), clip: false, background: true)[0][3] > 0
    }

    // Record the full sampled power bracket, then localize the first change
    // from drawn to absent in the positive Double representation.
    let exponents = [40, 80, 120, 126, 127, 128, 129]
    var bracket: (Double, Double)?
    var previous: Double?
    var previousDraws = false
    for exponent in exponents {
        let radius = Double(sign: .plus, exponent: exponent, significand: 1)
        let samples = render(CGFloat(radius), clip: false, background: true)
        let draws = samples[0][3] > 0
        r.record("background_power_\(exponent)", samples, as: .sample)
        r.record("clip_power_\(exponent)", render(CGFloat(radius), clip: true, background: false), as: .sample)
        r.record("unmasked_power_\(exponent)", render(CGFloat(radius), clip: false, background: false), as: .sample)
        if bracket == nil, let previous, previousDraws && !draws {
            bracket = (previous, radius)
        }
        previous = radius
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
    let radii = [lastDrawn.nextDown, lastDrawn, firstAbsent, firstAbsent.nextUp]
    for (index, radius) in radii.enumerated() {
        r.record("radius_\(index)", radius)
        r.record("radius_bits_\(index)", String(radius.bitPattern, radix: 16))
        r.record("background_\(index)", render(CGFloat(radius), clip: false, background: true), as: .sample)
        r.record("clip_\(index)", render(CGFloat(radius), clip: true, background: false), as: .sample)
        r.record("unmasked_\(index)", render(CGFloat(radius), clip: false, background: false), as: .sample)
    }
}
