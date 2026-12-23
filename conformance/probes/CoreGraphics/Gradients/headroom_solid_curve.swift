// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_headroom_solid_curve(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        let headrooms: [Float] = [1.01, 1.1, 1.25, 6, 16, 100]
        let colors: [[CGFloat]] = [0.25, 0.5, 0.75, 1, 1.5, 2, 4, 8]
            .map { (v: CGFloat) in [v, v, v] }

        // 16 adjacent pixels from x = 16 average out the spatial rounding.
        func pixels(_ draw: (CGContext) -> Void) -> [[Double]] {
            let width = 48
            let height = 16
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            return bytes.withUnsafeMutableBytes { buffer in
                let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                        bitsPerComponent: 8, bytesPerRow: width * 4,
                                        space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                draw(context)
                return (16..<32).map { x in
                    let offset = ((height - 1 - 8) * width + x) * 4
                    return (0..<4).map { Double(buffer[offset + $0]) / 255 }
                }
            }
        }

        for headroom in headrooms {
            var created: [Bool] = []
            var samples: [[[Double]]] = []
            for color in colors {
                let components = color + [1] + color + [1]
                let candidate = CGGradient(headroom: headroom, colorSpace: space, colorComponents: components, locations: [0, 1], count: 2)
                created.append(candidate != nil)
                guard let gradient = candidate else { continue }
                samples.append(pixels { context in
                    context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 8), end: CGPoint(x: 48, y: 8), options: [])
                })
            }
            let key = "headroom_" + String(Int((headroom * 100).rounded()))
            r.record(key + "_created", created)
            r.record(key, samples, as: .sample)
        }

        // The same solid grays through a shading with a constant function at headroom 2.
        var created: [Bool] = []
        var samples: [[[Double]]] = []
        for level in [CGFloat(0.5), 1, 2] {
            let info = UnsafeMutablePointer<CGFloat>.allocate(capacity: 1)
            info.initialize(to: level)
            defer { info.deallocate() }
            var callbacks = CGFunctionCallbacks(version: 0, evaluate: { info, _, output in
                let v = info!.load(as: CGFloat.self)
                output[0] = v
                output[1] = v
                output[2] = v
                output[3] = 1
            }, releaseInfo: nil)
            let function = CGFunction(info: info, domainDimension: 1, domain: [0, 1], rangeDimension: 4,
                                      range: [0, 4, 0, 4, 0, 4, 0, 1], callbacks: &callbacks)
            let candidate = function.flatMap {
                CGShading(axialHeadroom: 2, space: space, start: CGPoint(x: 0, y: 8), end: CGPoint(x: 48, y: 8),
                          function: $0, extendStart: false, extendEnd: false)
            }
            created.append(candidate != nil)
            guard let shading = candidate else { continue }
            samples.append(pixels { context in context.drawShading(shading) })
        }
        r.record("shading_created", created)
        r.record("shading", samples, as: .sample)
    }
}
