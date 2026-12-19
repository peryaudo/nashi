// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_BitmapContext_normal_blend_quantization(_ r: Recorder) {
    let width = 8
    let stride = 32
    let memory = UnsafeMutableRawPointer.allocate(byteCount: stride * width, alignment: 16)
    defer { memory.deallocate() }
    let bytes = memory.bindMemory(to: UInt8.self, capacity: stride * width)
    let destinations = [[0, 0, 0, 0], [1, 63, 127, 128], [17, 101, 254, 255]]
    let colors: [[CGFloat]] = [[0.1, 0.5, 0.9, 0.3], [0.25, 0.75, 0.01, 0.5], [0.501, 0.499, 0.999, 0.73], [0.0, 1.0, 0.5, 1.0]]
    let globalAlphas: [CGFloat] = [0, 0.17, 0.5, 0.91, 1]
    var results: [[Int]] = []
    for destination in destinations {
        for color in colors {
            for alpha in globalAlphas {
                for offset in 0..<(stride * width) {
                    bytes[offset] = UInt8(destination[offset % 4])
                }
                let c = CGContext(data: memory, width: width, height: width, bitsPerComponent: 8, bytesPerRow: stride, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                c.setFillColor(red: color[0], green: color[1], blue: color[2], alpha: color[3])
                c.setAlpha(alpha)
                c.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
                results.append((0..<4).map { Int(bytes[4 * stride + 16 + $0]) })
                withExtendedLifetime(c) {}
            }
        }
    }
    r.record("pixels", results)
}
