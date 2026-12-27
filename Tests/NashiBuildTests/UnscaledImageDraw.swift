// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import FoundationEssentials
import Glibc

let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
let gray = CGColorSpaceCreateDeviceGray()

func picture(_ width: Int, _ height: Int, _ space: CGColorSpace, _ alpha: UInt32, _ order: UInt32,
             translucent: Bool) -> CGImage {
    let size = (space.model == .rgb ? 3 : 1) + (alpha == 0 ? 0 : 1)
    let stride = width * size + 8
    var bytes = Data(count: stride * height)
    for y in 0..<height {
        for x in 0..<width {
            let a = translucent ? (x * 61 + y * 37) % 256 : 255
            for c in 0..<size {
                let first = [2, 4, 6].contains(alpha)
                let isAlpha = alpha != 0 && c == (first ? 0 : size - 1)
                let color = (x * 47 + y * 19 + c * 85 + 1) % 256
                // Include a row with color bytes above alpha in a premultiplied layout.
                let bounded = [1, 2].contains(alpha) && y != 1
                let value = isAlpha ? a : (bounded ? min(a, color) : color)
                bytes[y * stride + x * size + (order == 8192 ? size - 1 - c : c)] = UInt8(value)
            }
        }
    }
    return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: size * 8,
                   bytesPerRow: stride, space: space, bitmapInfo: CGBitmapInfo(rawValue: order | alpha),
                   provider: CGDataProvider(bytes: bytes)!, decode: nil,
                   shouldInterpolate: true, intent: .defaultIntent)!
}

func processorSeconds() -> Double {
    var time = timespec()
    precondition(clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &time) == 0)
    return Double(time.tv_sec) + Double(time.tv_nsec) / 1e9
}

func timeDraw() {
    let width = 1206, height = 2622
    let rect = CGRect(x: 0, y: 0, width: width, height: height)
    for (alpha, order) in [(UInt32(1), UInt32(0)), (2, 8192), (3, 0)] {
        let image = picture(width, height, rgb, alpha, order, translucent: false)
        var times: [Double] = []
        for _ in 0..<3 {
            let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: 0, space: rgb, bitmapInfo: 1)!
            let start = processorSeconds()
            context.draw(image, in: rect)
            times.append(processorSeconds() - start)
            precondition(context.data!.load(fromByteOffset: 3, as: UInt8.self) == 255)
        }
        let best = times.min()!
        print("Source layout \(alpha)/\(order) took \(best) s")
        precondition(best <= 0.1, "Unscaled sRGB draw took \(best) processor seconds")
    }
}

enum Placement: CaseIterable {
    case inside, horizontalClip, verticalClip, left, right, bottom, top

    var crossesBitmapEdge: Bool {
        switch self {
        case .left, .right, .bottom, .top: true
        case .inside, .horizontalClip, .verticalClip: false
        }
    }
}

func compare(_ width: Int, _ space: CGColorSpace, _ alpha: UInt32, _ order: UInt32, _ destination: UInt32,
             translucent: Bool, flips: Int, placement: Placement) {
    let height = width == 1 ? 1 : 3
    let image = picture(width, height, space, alpha, order, translucent: translucent)
    func render(rows: Bool) -> Data {
        let context = CGContext(data: nil, width: width + 4, height: 7, bitsPerComponent: 8,
                                bytesPerRow: 0, space: space, bitmapInfo: destination)!
        let size = context.bytesPerRow * context.height
        let storage = context.data!.bindMemory(to: UInt8.self, capacity: size)
        for offset in 0..<size {
            storage[offset] = UInt8(truncatingIfNeeded: offset * 23 + 61)
        }
        if placement == .horizontalClip {
            context.clip(to: CGRect(x: 0, y: 1.25, width: CGFloat(width + 4), height: 2.75))
        } else if placement == .verticalClip {
            context.clip(to: CGRect(x: 0.25, y: 0, width: CGFloat(width), height: 7))
        }
        let flipX = flips & 1 != 0, flipY = flips & 2 != 0
        var x = 1, y = flipY ? 4 - height : 1
        switch placement {
        case .inside, .horizontalClip: break
        case .verticalClip: x = flipX ? 3 : -1
        case .left: x = -1
        case .right: x = context.width - width + 1
        case .bottom: y = -1
        case .top: y = context.height - height + 1
        }
        context.translateBy(x: CGFloat(x + (flipX ? width : 0)), y: CGFloat(y + (flipY ? height : 0)))
        context.scaleBy(x: flipX ? -1 : 1, y: flipY ? -1 : 1)
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        if rows {
            context.draw(image, in: rect)
        } else {
            context.drawImage(image, in: rect, byTiling: false, forLayer: false, useUnscaledRows: false)
        }
        if placement.crossesBitmapEdge && alpha == 3 {
            // Straight-alpha images use the byte rows when enabled, and otherwise convert samples.
            precondition((context.imageComponentConversions == 0) == rows,
                         "Unexpected draw path at the \(placement) edge with flips \(flips)")
        }
        return Data(bytes: context.data!, count: size)
    }
    precondition(render(rows: true) == render(rows: false),
                 "Different pixels for \(width), \(alpha)/\(order), \(destination), \(translucent), \(flips), \(placement)")
}

func compareDraws() {
    for space in [rgb, gray] {
        let isRGB = space.model == .rgb
        let sourceOrders: [UInt32] = isRGB ? [0, 8192, 12288, 16384] : [0, 12288, 16384]
        let destinationOrders: [UInt32] = isRGB ? [0, 8192, 16384] : [0]
        let destinationAlphas: [UInt32] = isRGB ? [1, 2, 5, 6] : [0, 1, 5]
        for order in sourceOrders {
            for alpha in UInt32(0)...6 where order != 8192 || alpha != 0 {
                for destinationOrder in destinationOrders {
                    for destinationAlpha in destinationAlphas {
                        for width in [1, 5] {
                            for translucent in [false, true] {
                                for flips in 0..<4 {
                                    for placement in Placement.allCases where !placement.crossesBitmapEdge || width > 1 {
                                        compare(width, space, alpha, order, destinationOrder | destinationAlpha,
                                                translucent: translucent, flips: flips, placement: placement)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@main
enum UnscaledImageDraw {
    static func main() {
        if CommandLine.arguments.contains("time") {
            timeDraw()
        } else {
            compareDraws()
        }
    }
}
