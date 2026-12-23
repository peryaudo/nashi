// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_headroom_solid_mixed(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let space = CGColorSpace(name: CGColorSpace.extendedSRGB)!
        let headrooms: [Float] = [1.5, 2, 3, 4, 8]
        let colors: [[CGFloat]] = [[0.2, 0.55, 1.2], [2, 1.4, 0.4], [0.15, 0.35, 0.8], [0.85, 0.65, 0.2], [2, 2, 1], [2, 1, 1],
            [1, 0.5, 0.25], [4, 1, 0.25], [0.5, 0.25, 0.125], [4, 4, 0], [0, 2, 2], [2, -0.25, 0.5]]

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
    }
}
