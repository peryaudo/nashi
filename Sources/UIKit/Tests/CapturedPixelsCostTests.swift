// SPDX-License-Identifier: Apache-2.0

import XCTest

final class CapturedPixelsCostTests: XCTestCase {
    func testTwoHierarchyCapturesCopyWithoutSampling() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let (compiled, program) = try build.compile("""
            import Foundation
            import CoreGraphics
            import UIKit

            MainActor.assumeIsolated {
                let space = CGColorSpace(name: CGColorSpace.sRGB)!
                let rgba = CGImageAlphaInfo.premultipliedLast.rawValue
                let bounds = CGRect(x: 0, y: 0, width: 27, height: 35)
                let window = UIWindow(frame: bounds)
                let bytes = Data((0..<64).flatMap { _ -> [UInt8] in
                    [193, 53, 17, 255]
                })
                let image = CGImage(width: 8, height: 8, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 32,
                                    space: space, bitmapInfo: CGBitmapInfo(rawValue: rgba),
                                    provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
                                    shouldInterpolate: true, intent: .defaultIntent)!
                let view = UIImageView(image: UIImage(cgImage: image))
                view.frame = CGRect(x: 4, y: 6, width: 2, height: 2)
                window.addSubview(view)
                window.makeKeyAndVisible()

                let format = UIGraphicsImageRendererFormat()
                format.scale = 3
                format.preferredRange = .standard
                let renderer = UIGraphicsImageRenderer(size: bounds.size, format: format)
                let width = Int(bounds.width) * 3, height = Int(bounds.height) * 3
                let rect = CGRect(x: 0, y: 0, width: width, height: height)

                func copy(_ image: CGImage, clipped: Bool) -> Data {
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                            bytesPerRow: 0, space: space, bitmapInfo: rgba)!
                    context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
                    context.fill(rect)
                    if clipped { context.clip(to: rect) }
                    context.setBlendMode(.copy)
                    context.draw(image, in: rect)
                    if !clipped {
                        precondition(context.imageWeightComputations == 0, "a 1:1 copy computed filter weights")
                        precondition(context.imageComponentConversions == 0, "a 1:1 copy converted image components")
                    }
                    let stride = context.bytesPerRow
                    let pointer = context.data!
                    let offset = 19 * stride + 13 * 4
                    let data = withExtendedLifetime(context) { Data(bytes: pointer, count: stride * height) }
                    precondition(Array(data[offset..<(offset + 4)]) == [193, 53, 17, 255])
                    precondition(Array(data[0..<4]) == [0, 0, 0, 0])
                    return data
                }

                @MainActor
                func capture() -> CGImage {
                    renderer.image { _ in
                        precondition(window.drawHierarchy(in: bounds, afterScreenUpdates: true))
                    }.cgImage!
                }

                let first = capture()
                let pixels = copy(first, clipped: false)
                precondition(pixels == copy(first, clipped: true))
                precondition(pixels == copy(capture(), clipped: false))
            }
            """, name: "captured-pixels-cost", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.silentSuccess, result.everything)
    }
}
