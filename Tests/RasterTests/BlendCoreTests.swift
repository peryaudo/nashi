// SPDX-License-Identifier: Apache-2.0

import XCTest

final class BlendCoreTests: XCTestCase {
    private func assertPixel(_ actual: BlendPixel, _ expected: BlendPixel,
                             _ label: String, file: StaticString = #filePath, line: UInt = #line) {
        for channel in 0..<4 {
            XCTAssertEqual(actual[channel], expected[channel], accuracy: 1e-12,
                           "\(label), channel \(channel)", file: file, line: line)
        }
    }

    func testEveryMode() {
        let source = BlendPixel(0.6, 0.2, 0.2, 1)
        let destination = BlendPixel(0.2, 0.4, 0.4, 1)
        // Hand calculations: for translucent operands each alpha is 1/2.
        // Artistic modes have base RGB (0.2, 0.15, 0.15), overlap 1/4,
        // and output alpha 3/4. Hue uses luminance 0.34 and span 0.2:
        // (0.48, 0.28, 0.28). Saturation uses span 0.4 and luminance 0.34:
        // (0.06, 0.46, 0.46). Dodge and burn clip after adding the base.
        let cases: [(BlendOperation, BlendPixel, BlendPixel)] = [
            (.normal,       .init(0.6, 0.2, 0.2, 1), .init(0.35, 0.2, 0.2, 0.75)),
            (.multiply,     .init(0.12, 0.08, 0.08, 1), .init(0.23, 0.17, 0.17, 0.75)),
            (.screen,       .init(0.68, 0.52, 0.52, 1), .init(0.37, 0.28, 0.28, 0.75)),
            (.overlay,      .init(0.24, 0.16, 0.16, 1), .init(0.26, 0.19, 0.19, 0.75)),
            (.darken,       .init(0.2, 0.2, 0.2, 1), .init(0.25, 0.2, 0.2, 0.75)),
            (.lighten,      .init(0.6, 0.4, 0.4, 1), .init(0.35, 0.25, 0.25, 0.75)),
            (.colorDodge,   .init(0.5, 0.5, 0.5, 1), .init(0.325, 0.275, 0.275, 0.75)),
            (.colorBurn,    .init(0, 0, 0, 1), .init(7.0/60, 0, 0, 0.75)),
            (.softLight,    .init(0.232, 0.256, 0.256, 1), .init(0.258, 0.214, 0.214, 0.75)),
            (.hardLight,    .init(0.36, 0.16, 0.16, 1), .init(0.29, 0.19, 0.19, 0.75)),
            (.difference,   .init(0.4, 0.2, 0.2, 1), .init(0.3, 0.2, 0.2, 0.75)),
            (.exclusion,    .init(0.56, 0.44, 0.44, 1), .init(0.34, 0.26, 0.26, 0.75)),
            (.hue,          .init(0.48, 0.28, 0.28, 1), .init(0.32, 0.22, 0.22, 0.75)),
            (.saturation,   .init(0.06, 0.46, 0.46, 1), .init(0.215, 0.265, 0.265, 0.75)),
            (.color,        .init(0.62, 0.22, 0.22, 1), .init(0.355, 0.205, 0.205, 0.75)),
            (.luminosity,   .init(0.18, 0.38, 0.38, 1), .init(0.245, 0.245, 0.245, 0.75)),
            (.clear,        .zero, .zero),
            (.copy,         source, .init(0.3, 0.1, 0.1, 0.5)),
            (.sourceIn,     source, .init(0.15, 0.05, 0.05, 0.25)),
            (.sourceOut,    .zero, .init(0.15, 0.05, 0.05, 0.25)),
            (.sourceAtop,   source, .init(0.2, 0.15, 0.15, 0.5)),
            (.destinationOver, destination, .init(0.25, 0.25, 0.25, 0.75)),
            (.destinationIn, destination, .init(0.05, 0.1, 0.1, 0.25)),
            (.destinationOut, .zero, .init(0.05, 0.1, 0.1, 0.25)),
            (.destinationAtop, destination, .init(0.2, 0.15, 0.15, 0.5)),
            (.xor,          .zero, .init(0.2, 0.15, 0.15, 0.5)),
            (.plusDarker,   .init(0, 0, 0, 1), .init(0.4, 0.3, 0.3, 1)),
            (.plusLighter,  .init(0.8, 0.6, 0.6, 1), .init(0.4, 0.3, 0.3, 1)),
        ]
        XCTAssertEqual(cases.map { $0.0 }, BlendOperation.allCases)
        for (mode, opaque, translucent) in cases {
            assertPixel(mode.composite(source: source, destination: destination), opaque, "\(mode) opaque")
            assertPixel(mode.composite(source: source * 0.5, destination: destination * 0.5),
                        translucent, "\(mode) translucent")
            assertPixel(mode.composite(source: source, destination: destination * 0.5, globalAlpha: 0.5),
                        translucent, "\(mode) global alpha")
            assertPixel(mode.composite(source: source, destination: destination, coverage: 0),
                        destination, "\(mode) zero coverage")
        }
    }

    func testArtisticLimitsAndPlusModes() {
        let red = BlendPixel(1, 0, 0, 1)
        let cyan = BlendPixel(0, 1, 1, 1)
        assertPixel(BlendOperation.colorDodge.composite(source: red, destination: cyan),
                    cyan, "zero destination and unit source")
        assertPixel(BlendOperation.colorBurn.composite(source: red, destination: cyan),
                    cyan, "unit destination and zero source")
        assertPixel(BlendOperation.color.composite(source: red, destination: cyan),
                    .init(1, 4.0/7, 4.0/7, 1), "luminance-preserving highlight clipping")
        assertPixel(BlendOperation.color.composite(source: cyan, destination: red),
                    .init(0, 3.0/7, 3.0/7, 1), "luminance-preserving shadow clipping")
        let source = BlendPixel(0.6, 0.3, 0, 0.75)
        let destination = BlendPixel(0.5, 0.2, 0, 0.5)
        assertPixel(BlendOperation.plusDarker.composite(source: source, destination: destination),
                    .init(0.85, 0.25, 0, 1), "plusDarker saturated alpha")
        assertPixel(BlendOperation.plusLighter.composite(source: source, destination: destination),
                    .init(1, 0.5, 0, 1), "plusLighter saturated alpha")
        for mode in BlendOperation.allCases.prefix(16) {
            assertPixel(mode.composite(source: .zero, destination: destination), destination, "\(mode) transparent source")
            assertPixel(mode.composite(source: source, destination: .zero), source, "\(mode) transparent destination")
        }
        XCTAssertEqual(BlendOperation(blendModeRawValue: -1), .normal)
        XCTAssertEqual(BlendOperation(blendModeRawValue: 28), .normal)
        XCTAssertEqual(BlendOperation(blendModeRawValue: 15), .luminosity)
    }

    func testFractionalCoverageOfDestructiveModes() {
        let source = BlendPixel(0.4, 0.2, 0.1, 0.5)
        let destination = BlendPixel(0.1, 0.2, 0.3, 0.5)
        // Half coverage averages the destination with the full composite.
        // With global alpha 1/2, sourceIn contributes 1/4 of the source,
        // and destinationIn contributes 1/4 of the destination.
        let cases: [(BlendOperation, BlendPixel, BlendPixel)] = [
            (.clear, .init(0.05, 0.1, 0.15, 0.25), .init(0.05, 0.1, 0.15, 0.25)),
            (.copy, .init(0.15, 0.15, 0.175, 0.375), .init(0.25, 0.2, 0.2, 0.5)),
            (.sourceIn, .init(0.1, 0.125, 0.1625, 0.3125), .init(0.15, 0.15, 0.175, 0.375)),
            (.destinationIn, .init(0.0625, 0.125, 0.1875, 0.3125), .init(0.075, 0.15, 0.225, 0.375)),
        ]
        for (mode, halfAlpha, fullAlpha) in cases {
            assertPixel(mode.composite(source: source, destination: destination,
                                       coverage: 0.5, globalAlpha: 0.5),
                        halfAlpha, "\(mode) half global alpha")
            assertPixel(mode.composite(source: source, destination: destination,
                                       coverage: 0.5, globalAlpha: 1),
                        fullAlpha, "\(mode) full global alpha")
        }
    }

    func testClippingModesScaleTheQuantizedSourceByCoverage() {
        let source = BlendPixel(184, 61, 122, 204) / 255
        let destination = BlendPixel(134, 96, 163, 191) / 255
        // BlendModes/fractional_coverage_six_modes, the colorBurn edge at coverage 127/255.
        let burned = BlendOperation.colorBurn.composite(source: source, destination: destination,
                                                        coverage: 127.0 / 255, levels: 255)
        XCTAssertEqual((burned * 255).rounded(.toNearestOrAwayFromZero), .init(155, 12, 171, 217))
        let lighter = BlendOperation.plusLighter.composite(source: source, destination: destination,
                                                          coverage: 127.0 / 255, levels: 255)
        XCTAssertEqual((lighter * 255).rounded(.toNearestOrAwayFromZero), .init(226, 126, 224, 255))
    }

    func testNonseparableByteArithmetic() {
        // BlendModes/luminosity_alpha_grid, the first sample, to one byte; exact
        // arithmetic in floating point is two bytes off in red.
        let result = BlendOperation.luminosity.composite(
            source: .init(145, 107, 122, 153) / 255, destination: .init(13, 230, 179, 255) / 255, levels: 255)
        for (channel, expected) in [59.0, 245, 201, 255].enumerated() {
            XCTAssertEqual((result[channel] * 255).rounded(), expected, accuracy: 1, "channel \(channel)")
        }
    }

    func testClippedGroupSourceKeepsTheUncoveredDestination() {
        let source = BlendPixel(0.25, 0, 0, 0.25)
        let destination = BlendPixel(0, 0.5, 0, 0.5)
        assertPixel(BlendOperation.copy.composite(clippedSource: source, destination: destination,
                                                  coverage: 0.5, levels: 255),
                    .init(0.25, 0.25, 0, 0.5), "copy")
        assertPixel(BlendOperation.destinationOver.composite(clippedSource: source, destination: destination,
                                                             coverage: 0.5, levels: 255),
                    .init(0.125, 0.5, 0, 0.625), "destinationOver")
    }

    func testNonseparableGrayAlpha() {
        // BlendModes/gray_alpha_range_hue: stored destination and source bytes,
        // coverage, and the recorded gray and alpha, to one byte.
        let cases: [(Double, Double, Double, Double, Double, Double, Double)] = [
            (102, 128, 89, 255, 255, 44, 129),
            (204, 255, 89, 255, 255, 0, 3),
            (204, 255, 89, 255, 127, 102, 130),
            (51, 64, 54, 153, 255, 60, 218),
            (0, 0, 54, 153, 255, 54, 153),
            // BlendModes/gray_alpha_faint_hue, destination 100 source 5.
            (204, 255, 4, 13, 255, 193, 244),
        ]
        for (dg, da, sg, sa, coverage, gray, alpha) in cases {
            let result = BlendOperation.compositeNonseparableGrayAlpha(
                source: BlendPixel(sg, sg, sg, sa) / 255, destination: BlendPixel(dg, dg, dg, da) / 255,
                coverage: coverage / 255) * 255
            XCTAssertEqual(result.x, gray, accuracy: 1, "gray over \(dg), \(da) at \(coverage)")
            XCTAssertEqual(result.w, alpha, accuracy: 1, "alpha over \(dg), \(da) at \(coverage)")
        }
        let destination = BlendPixel(0.5, 0.5, 0.5, 0.5)
        assertPixel(BlendOperation.compositeNonseparableGrayAlpha(source: .zero, destination: destination, coverage: 1),
                    destination, "transparent source")
    }

    func testAlphaOnlyBytes() {
        // BlendModes/alpha_only_compositing and alpha_only_separable: destination
        // byte 128, source alpha 153, and the recorded byte, to one byte.
        let cases: [(BlendOperation, Double)] = [
            (.clear, 0), (.sourceIn, 153), (.sourceOut, 0), (.sourceAtop, 204),
            (.destinationOver, 128), (.destinationIn, 77), (.destinationOut, 52),
            (.destinationAtop, 77), (.xor, 52), (.plusDarker, 255), (.plusLighter, 255),
            (.multiply, 204), (.difference, 204), (.hue, 204),
        ]
        for (mode, expected) in cases {
            let result = mode.compositeAlphaOnly(source: 153.0 / 255, destination: 128.0 / 255, coverage: 1)
            XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode)")
        }
    }

    func testAlphaOnlyLayerEnd() {
        // BlendModes/alpha_only_layer_end_ probes: destination byte 128, layer
        // alpha 255 and 153, and the recorded bytes, to one byte.
        let cases: [(BlendOperation, Double, Double)] = [
            (.clear, 0, 52), (.sourceIn, 128, 128), (.sourceOut, 0, 52), (.sourceAtop, 191, 166),
            (.destinationIn, 65, 90), (.xor, 64, 90), (.plusLighter, 255, 205), (.multiply, 191, 166),
        ]
        for (mode, opaque, translucent) in cases {
            for (layer, expected) in [(255.0, opaque), (153.0, translucent)] {
                let result = mode.endAlphaOnlyLayer(layer: layer / 255, destination: 128.0 / 255, globalAlpha: 1)
                XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode) layer \(layer)")
            }
            XCTAssertEqual(mode.endAlphaOnlyLayer(layer: 0, destination: 128.0 / 255, globalAlpha: 1), 128.0 / 255,
                           accuracy: 1e-12, "\(mode) transparent layer")
        }
        // The _range_ probes at destination byte 64 and global alpha 0.5.
        let halved: [(BlendOperation, Double, Double)] = [
            (.clear, 0, 26), (.sourceIn, 32, 45), (.sourceAtop, 87, 78), (.destinationIn, 9, 31),
            (.destinationOut, 56, 60), (.plusLighter, 96, 84),
        ]
        for (mode, opaque, translucent) in halved {
            for (layer, expected) in [(255.0, opaque), (153.0, translucent)] {
                let result = mode.endAlphaOnlyLayer(layer: layer / 255, destination: 64.0 / 255, globalAlpha: 0.5)
                XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode) layer \(layer) halved")
            }
        }
    }

    func testAlphaOnlyLayerEndLimitsThePlusSumAfterTheMix() {
        // BlendModes/alpha_only_layer_end_range_compositing, destination byte 191,
        // layer alpha 153: the recorded bytes at global alpha 1 and 0.5.
        for mode in [BlendOperation.plusDarker, .plusLighter] {
            for (globalAlpha, expected) in [(1.0, 255.0), (0.5, 249.0)] {
                let result = mode.endAlphaOnlyLayer(layer: 153.0 / 255, destination: 191.0 / 255,
                                                    globalAlpha: globalAlpha)
                XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode) global \(globalAlpha)")
            }
        }
    }

    func testAlphaOnlyImagePixels() {
        // BlendModes/alpha_only_layer_pixels_ probes: pixel (20,200,30,204) over
        // destination byte 64, tiled and single, to one byte.
        let cases: [(BlendOperation, Double, Double)] = [
            (.clear, 0, 0), (.sourceIn, 204, 204), (.sourceOut, 0, 0), (.sourceAtop, 204, 216),
            (.destinationOver, 64, 64), (.destinationIn, 64, 6), (.destinationOut, 0, 59),
            (.destinationAtop, 64, 6), (.xor, 0, 59), (.plusDarker, 255, 84), (.plusLighter, 255, 84),
            (.multiply, 204, 78), (.hue, 204, 78),
        ]
        for (mode, tiled, single) in cases {
            for (isTiled, expected) in [(true, tiled), (false, single)] {
                let result = mode.compositeAlphaOnlyImage(value: 20.0 / 255, alpha: 204.0 / 255,
                                                          destination: 64.0 / 255, coverage: 1,
                                                          tiled: isTiled, partial: false)
                XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode) tiled \(isTiled)")
            }
        }
    }

    func testGrayByteArithmetic() {
        func pixel(_ gray: Double, _ alpha: Double) -> BlendPixel { BlendPixel(gray, gray, gray, alpha) / 255 }
        // A wholly covered wrapping fill negates the source modulo 256.
        assertPixel(BlendOperation.plusLighter.compositeWrappedGrayFill(
            source: pixel(0, 64), destination: pixel(0, 0), coverage: 255), pixel(0, 192), "wrap")
        assertPixel(BlendOperation.plusLighter.compositeWrappedGrayFill(
            source: pixel(13, 64), destination: pixel(0, 0), coverage: 127), pixel(115, 192), "half wrap")
        // Hard light one level past the middle wraps only with an alpha byte.
        assertPixel(BlendOperation.hardLight.compositeGray(
            source: pixel(128, 255), destination: pixel(255, 255), coverage: 255, hasAlphaByte: true),
            pixel(0, 255), "hard light with alpha")
        assertPixel(BlendOperation.hardLight.compositeGray(
            source: pixel(128, 255), destination: pixel(255, 255), coverage: 255, hasAlphaByte: false),
            pixel(255, 255), "hard light without alpha")
        // The covered source rounds up without an alpha byte.
        assertPixel(BlendOperation.normal.compositeGray(
            source: pixel(54, 153), destination: pixel(0, 0), coverage: 127, hasAlphaByte: true),
            pixel(26, 76), "rounded down")
        assertPixel(BlendOperation.normal.compositeGray(
            source: pixel(54, 153), destination: pixel(0, 0), coverage: 127, hasAlphaByte: false),
            pixel(27, 77), "rounded up")
        assertPixel(BlendOperation.compositeWrappedDestinationAtop(
            source: pixel(38, 153), destination: pixel(0, 64), coverage: 255), pixel(166, 153), "destination atop")
    }

    func testPartlyCoveredAlphaOnlyImagePixels() {
        // BlendModes/alpha_only_layer_coverage_image_ probes, "red low" over
        // destination byte 64: the half-covered and inner bytes of an untiled
        // draw, and of a tiled one whose edge is covered a quarter.
        let cases: [(BlendOperation, Double, Double, Double, Double)] = [
            (.clear, 33, 0, 49, 0), (.sourceIn, 42, 20, 98, 204), (.sourceAtop, 71, 78, 98, 204),
            (.destinationIn, 34, 6, 64, 64), (.destinationOut, 61, 59, 49, 0),
            (.plusLighter, 74, 84, 115, 255), (.multiply, 71, 78, 98, 204),
        ]
        for (mode, edge, inner, tiledEdge, tiledInner) in cases {
            for (tiled, coverage, expected) in [(false, 127.0, edge), (false, 255, inner),
                                                (true, 63, tiledEdge), (true, 255, tiledInner)] {
                let result = mode.compositeAlphaOnlyImage(value: 20.0 / 255, alpha: 204.0 / 255,
                                                          destination: 64.0 / 255, coverage: coverage / 255,
                                                          tiled: tiled, partial: true)
                XCTAssertEqual(result * 255, expected, accuracy: 1, "\(mode) tiled \(tiled) at \(coverage)")
            }
        }
    }

    func testCoverageAndAlphaLimits() {
        let source = BlendPixel(0.5, 0, 0, 0.5)
        let destination = BlendPixel(0, 0.5, 0, 0.5)
        assertPixel(BlendOperation.copy.composite(source: source, destination: destination,
                                                 coverage: 0.5, globalAlpha: 0.5),
                    .init(0.125, 0.25, 0, 0.375), "copy")
        assertPixel(BlendOperation.clear.composite(source: source, destination: destination,
                                                  coverage: 0.5, globalAlpha: 0),
                    .init(0, 0.25, 0, 0.25), "clear")
        for value in [-Double.infinity, -1, Double.nan] {
            assertPixel(BlendOperation.copy.composite(source: source, destination: destination, coverage: value),
                        destination, "coverage \(value)")
            assertPixel(BlendOperation.copy.composite(source: source, destination: destination, globalAlpha: value),
                        .zero, "alpha \(value)")
        }
        for value in [Double.infinity, 2] {
            assertPixel(BlendOperation.copy.composite(source: source, destination: destination, coverage: value),
                        source, "coverage \(value)")
            assertPixel(BlendOperation.copy.composite(source: source, destination: destination, globalAlpha: value),
                        source, "alpha \(value)")
        }
    }
}
