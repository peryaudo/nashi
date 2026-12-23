// SPDX-License-Identifier: Apache-2.0
import XCTest

// docs/spec/CoreGraphics/ColorSpaces.md, "Wide spaces": CGColor conversions among Display P3,
// BT.2020, BT.709 and XYZ. The expected values are computed here from the published chromaticities
// (ITU-R BT.709 and BT.2020, Display P3), the Bradford adaptation of ICC.1 and each space's curve.
final class ColorConversionTests: XCTestCase {
    func testWideSpacesConvertByTheirPublishedColorimetry() throws {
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
            typealias Matrix = [[Double]]
            func times(_ m: Matrix, _ v: [Double]) -> [Double] { m.map { $0[0] * v[0] + $0[1] * v[1] + $0[2] * v[2] } }
            func product(_ a: Matrix, _ b: Matrix) -> Matrix {
                a.map { row in (0..<3).map { j in row[0] * b[0][j] + row[1] * b[1][j] + row[2] * b[2][j] } }
            }
            func inverse(_ m: Matrix) -> Matrix {
                func cofactor(_ i: Int, _ j: Int) -> Double {
                    m[(i + 1) % 3][(j + 1) % 3] * m[(i + 2) % 3][(j + 2) % 3]
                        - m[(i + 1) % 3][(j + 2) % 3] * m[(i + 2) % 3][(j + 1) % 3]
                }
                let determinant = (0..<3).reduce(0) { $0 + m[0][$1] * cofactor(0, $1) }
                return (0..<3).map { i in (0..<3).map { j in cofactor(j, i) / determinant } }
            }
            func white(_ x: Double, _ y: Double) -> [Double] { [x / y, 1, (1 - x - y) / y] }
            let d65 = white(0.3127, 0.3290), d50 = [0.9642, 1, 0.8249]
            func toXYZ(_ primaries: [(Double, Double)]) -> Matrix {
                let columns = primaries.map { white($0.0, $0.1) }
                let unscaled = (0..<3).map { row in columns.map { $0[row] } }
                let scale = times(inverse(unscaled), d65)
                return unscaled.map { row in (0..<3).map { row[$0] * scale[$0] } }
            }
            let bt709 = toXYZ([(0.640, 0.330), (0.300, 0.600), (0.150, 0.060)])
            let p3 = toXYZ([(0.680, 0.320), (0.265, 0.690), (0.150, 0.060)])
            let bt2020 = toXYZ([(0.708, 0.292), (0.170, 0.797), (0.131, 0.046)])
            let bradford: Matrix = [[0.8951, 0.2664, -0.1614], [-0.7502, 1.7135, 0.0367], [0.0389, -0.0685, 1.0296]]
            let from = times(bradford, d50), to = times(bradford, d65)
            let adaptation = product(inverse(bradford), product(
                (0..<3).map { i in (0..<3).map { $0 == i ? to[i] / from[i] : 0 } }, bradford))

            func decodeSRGB(_ v: Double) -> Double { v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
            func encodeSRGB(_ v: Double) -> Double {
                min(1, max(0, v <= 0.0031308 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055))
            }
            let linear: (Double) -> Double = { $0 }
            let display: (Double) -> Double = { pow($0, 2.4) }
            let media: (Double) -> Double = { pow($0, 502.0 / 256) }
            let fromP3 = product(inverse(bt709), p3), from2020 = product(inverse(bt709), bt2020)
            let fromXYZ = product(inverse(bt709), adaptation)
            let same: Matrix = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
            let spaces: [(CFString, (Double) -> Double, Matrix, Double)] = [
                (CGColorSpace.displayP3, decodeSRGB, fromP3, 1e-4),
                (CGColorSpace.extendedDisplayP3, decodeSRGB, fromP3, 1e-4),
                (CGColorSpace.linearDisplayP3, linear, fromP3, 1e-4),
                (CGColorSpace.extendedLinearDisplayP3, linear, fromP3, 1e-4),
                (CGColorSpace.itur_709, display, same, 2e-6),
                (CGColorSpace.coreMedia709, media, same, 2e-6),
                (CGColorSpace.itur_2020, display, from2020, 1e-4),
                (CGColorSpace.extendedITUR_2020, display, from2020, 1e-4),
                (CGColorSpace.itur_2020_sRGBGamma, decodeSRGB, from2020, 1e-4),
                (CGColorSpace.linearITUR_2020, linear, from2020, 1e-4),
                (CGColorSpace.extendedLinearITUR_2020, linear, from2020, 1e-4),
                (CGColorSpace.genericXYZ, linear, fromXYZ, 2e-4),
            ]
            func expected(_ values: [Double], _ curve: (Double) -> Double, _ matrix: Matrix) -> [Double] {
                times(matrix, values.map(curve)).map(encodeSRGB)
            }
            let sample = [0.25, 0.5, 0.75]
            for (name, curve, matrix, tolerance) in spaces {
                let got = convert([0.25, 0.5, 0.75, 1], space(name), srgb)
                expect(got, expected(sample, curve, matrix) + [1], tolerance, "\\(name)")
            }

            // There and back through every destination, from a color inside all the gamuts.
            let extended = space(CGColorSpace.extendedSRGB)
            let start: [CGFloat] = [0.3, 0.5, 0.6, 0.5]
            var destinations = spaces.map { space($0.0) }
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
            let half = decodeSRGB(0.5)
            expect(fromGray, [half, half, half, 1], 1e-5, "from gray")

            // Drawing converts a wide color into the bitmap's space.
            let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                    space: srgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.setFillColor(CGColor(colorSpace: space(CGColorSpace.itur_709), components: [0.25, 0.5, 0.75, 1])!)
            context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
            func levels(_ values: [Double]) -> [Int] { values.map { Int(($0 * 255).rounded()) } + [255] }
            func close(_ got: [Int], _ want: [Int]) -> Bool { zip(got, want).allSatisfy { abs($0 - $1) <= 1 } }
            let filled = (0..<4).map { Int(bytes[$0]) }
            precondition(close(filled, levels(expected(sample, display, same))), "pixel \\(filled)")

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
            let stored: [UInt8] = [64, 128, 192]
            let samples = stored.map { Double($0) / 255 }
            for (name, curve, matrix, _) in spaces where name != CGColorSpace.genericXYZ {
                let got = drawn(image(stored + [0], space(name), bits: 32))
                precondition(close(got, levels(expected(samples, curve, matrix))), "image \\(name): \\(got)")
            }
            let wanted = levels(expected(samples, display, same))
            let table = stored
            let indexed = CGColorSpace(indexedBaseSpace: space(CGColorSpace.itur_709), last: 0, colorTable: table)!
            precondition(close(drawn(image([0], indexed, bits: 8)), wanted), "indexed")
            let opaque: [UInt8] = [0]
            let mask = CGImage(maskWidth: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: 1,
                               provider: CGDataProvider(data: Data(opaque) as CFData)!, decode: nil,
                               shouldInterpolate: false)!
            let masked = image(stored + [0], space(CGColorSpace.itur_709), bits: 32).masking(mask)!
            precondition(close(drawn(masked), wanted), "masked \\(drawn(masked))")
            """
        let (compiled, program) = try build.compile(source, name: "wide-color-conversions", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.silentSuccess, result.everything)
    }
}
