// SPDX-License-Identifier: Apache-2.0
import XCTest

// docs/spec/CoreGraphics/ColorSpaces.md, "Wide spaces": CGColor conversions among Display P3,
// BT.2020, BT.709 and XYZ, which the area's probes reach only behind spaces that still trap.
final class ColorConversionTests: XCTestCase {
    func testWideSpacesConvertAsTheGoldensRecord() throws {
        let build = try ModuleBuild.made()
        var repository = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { repository.deleteLastPathComponent() }
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import CoreGraphics
            import Foundation
            func space(_ name: CFString) -> CGColorSpace { CGColorSpace(name: name)! }
            func convert(_ values: [CGFloat], _ from: CGColorSpace, _ to: CGColorSpace) -> [Double] {
                CGColor(colorSpace: from, components: values)!
                    .converted(to: to, intent: .defaultIntent, options: nil)!.components!.map { Double($0) }
            }
            func expect(_ got: [Double], _ want: [Double], _ tolerance: Double, _ label: String) {
                precondition(got.count == want.count && zip(got, want).allSatisfy { abs($0 - $1) <= tolerance },
                             "\\(label): \\(got)")
            }
            let srgb = space(CGColorSpace.sRGB)
            // Goldens icc_color_roundtrip_1, 3, 4, 5 and xyz of CoreGraphics/ColorSpaces.
            let recorded: [(CFString, [Double], Double)] = [
                (CGColorSpace.displayP3, [0.103986, 0.405943, 0.616995], 1e-4),
                (CGColorSpace.extendedDisplayP3, [0.103986, 0.405943, 0.616995], 1e-4),
                (CGColorSpace.linearDisplayP3, [0.430159, 0.671465, 0.81154], 1e-4),
                (CGColorSpace.extendedLinearDisplayP3, [0.430159, 0.671465, 0.81154], 1e-4),
                (CGColorSpace.itur_709, [0.156, 0.367, 0.578], 2e-6),
                (CGColorSpace.coreMedia709, [0.22824, 0.444014, 0.640007], 2e-6),
                (CGColorSpace.itur_2020, [0, 0.381971, 0.598476], 1e-4),
                (CGColorSpace.extendedITUR_2020, [0, 0.381971, 0.598476], 1e-4),
                (CGColorSpace.itur_2020_sRGBGamma, [0, 0.415172, 0.620004], 1e-4),
                (CGColorSpace.linearITUR_2020, [0.255986, 0.682343, 0.813734], 1e-4),
                (CGColorSpace.extendedLinearITUR_2020, [0.255986, 0.682343, 0.813734], 1e-4),
                (CGColorSpace.genericXYZ, [0, 0.792261, 0.88921], 2e-4),
            ]
            for (name, want, tolerance) in recorded {
                let got = convert([0.2, 0.4, 0.6, 1], space(name), srgb)
                expect(got, want + [1], tolerance, "\\(name)")
            }

            // There and back through every destination, from a color inside all the gamuts.
            let extended = space(CGColorSpace.extendedSRGB)
            let start: [CGFloat] = [0.3, 0.5, 0.6, 0.5]
            var destinations = recorded.map { space($0.0) }
            destinations.append(CGColorSpaceCreateExtended(space(CGColorSpace.itur_709))!)
            destinations.append(CGColorSpaceCreateExtended(space(CGColorSpace.itur_2020_sRGBGamma))!)
            for variant in [CGColorSpaceCreateLinearized, CGColorSpaceCreateExtended,
                            CGColorSpaceCreateExtendedLinearized] {
                destinations.append(variant(space(CGColorSpace.coreMedia709))!)
            }
            for destination in destinations {
                let there = convert(start, extended, destination)
                let back = convert(there.map { CGFloat($0) }, destination, extended)
                expect(back, start.map { Double($0) }, 1e-5, "\\(destination.name ?? "unnamed") \\(there)")
            }

            // White stays white, and XYZ's white is D50.
            expect(convert([1, 1, 1, 1], srgb, space(CGColorSpace.itur_2020)), [1, 1, 1, 1], 1e-6, "2020 white")
            expect(convert([1, 1, 1, 1], srgb, space(CGColorSpace.genericXYZ)), [0.9642, 1, 0.8251, 1], 1e-3, "D50")
            // A bounded destination clips; an extended one keeps the sign.
            let green = convert([0, 1, 0, 1], space(CGColorSpace.itur_2020), srgb)
            expect(green, [0, 1, 0, 1], 0, "clipped")
            precondition(convert([0, 1, 0, 1], space(CGColorSpace.itur_2020), extended)[0] < -0.5, "negative")
            // Gray from a wide space, and a gray into one.
            let gray = space(CGColorSpace.genericGrayGamma2_2)
            expect(convert([0.5, 0.5, 0.5, 1], space(CGColorSpace.itur_2020), gray),
                   convert(convert([0.5, 0.5, 0.5, 1], space(CGColorSpace.itur_2020), srgb).map { CGFloat($0) },
                           srgb, gray), 1e-6, "to gray")
            let fromGray = convert([0.5, 1], gray, space(CGColorSpace.linearITUR_2020))
            expect(fromGray, [0.214041, 0.214041, 0.214041, 1], 1e-5, "from gray")

            // Drawing converts a wide color into the bitmap's space.
            let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                    space: srgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(CGColor(colorSpace: space(CGColorSpace.itur_709), components: [0.2, 0.4, 0.6, 1])!)
            context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
            let pixel = (0..<4).map { Int(bytes[$0]) }
            precondition(pixel == [40, 94, 147, 255], "pixel \\(pixel)")

            // An image's samples convert as a color does, plain, indexed or masked.
            func image(_ bytes: [UInt8], _ name: CGColorSpace, bits: Int) -> CGImage {
                CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: bits, bytesPerRow: bits / 8,
                        space: name,
                        bitmapInfo: CGBitmapInfo(rawValue: (bits == 32 ? CGImageAlphaInfo.noneSkipLast
                                                            : CGImageAlphaInfo.none).rawValue),
                        provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                        shouldInterpolate: false, intent: .defaultIntent)!
            }
            func drawn(_ image: CGImage) -> [Int] {
                context.clear(CGRect(x: 0, y: 0, width: 1, height: 1))
                context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
                return (0..<4).map { Int(bytes[$0]) }
            }
            for (name, want, _) in recorded where name != CGColorSpace.genericXYZ {
                let got = drawn(image([51, 102, 153, 0], space(name), bits: 32))
                let levels = want.map { Int(($0 * 255).rounded()) } + [255]
                precondition(zip(got, levels).allSatisfy { abs($0 - $1) <= 1 }, "image \\(name): \\(got)")
            }
            let table: [UInt8] = [51, 102, 153]
            let indexed = CGColorSpace(indexedBaseSpace: space(CGColorSpace.itur_709), last: 0, colorTable: table)!
            precondition(drawn(image([0], indexed, bits: 8)) == [40, 94, 147, 255], "indexed")
            let opaque: [UInt8] = [0]
            let mask = CGImage(maskWidth: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 1,
                               provider: CGDataProvider(data: Data(opaque) as CFData)!, decode: nil,
                               shouldInterpolate: false)!
            let masked = image([51, 102, 153, 0], space(CGColorSpace.itur_709), bits: 32).masking(mask)!
            precondition(drawn(masked) == [40, 94, 147, 255], "masked \\(drawn(masked))")
            """
        let (compiled, program) = try build.compile(source, name: "wide-color-conversions", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.silentSuccess, result.everything)
    }
}
