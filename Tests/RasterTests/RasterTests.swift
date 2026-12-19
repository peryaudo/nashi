// SPDX-License-Identifier: Apache-2.0

import CNashiFreeType
import CNashiPixman
import XCTest

final class RasterTests: XCTestCase {
    func testOutlineCoverageAndSolidColorComposite() throws {
        var library: FT_Library?
        XCTAssertEqual(FT_Init_FreeType(&library), 0)
        let renderer = try XCTUnwrap(library)
        defer { XCTAssertEqual(FT_Done_FreeType(renderer), 0) }

        // A rectangle from x = 0.5 to x = 2.5, one pixel high, in 26.6 coordinates.
        var points = [FT_Vector(x: 32, y: 0), FT_Vector(x: 160, y: 0),
                      FT_Vector(x: 160, y: 64), FT_Vector(x: 32, y: 64)]
        var tags = [CChar](repeating: 1, count: 4) // All points are on the outline.
        var contours: [Int16] = [3]
        // pixman's A8 bitmap requires a four-byte-aligned buffer and stride.
        var mask = [UInt32](repeating: 0, count: 1)
        let rasterStatus = points.withUnsafeMutableBufferPointer { points in
            tags.withUnsafeMutableBufferPointer { tags in
                contours.withUnsafeMutableBufferPointer { contours in
                    mask.withUnsafeMutableBytes { bytes in
                        var outline = FT_Outline(n_contours: 1, n_points: 4, points: points.baseAddress,
                                                 tags: tags.baseAddress, contours: contours.baseAddress, flags: 0)
                        var bitmap = FT_Bitmap()
                        bitmap.width = 4
                        bitmap.rows = 1
                        bitmap.pitch = 4
                        bitmap.buffer = bytes.bindMemory(to: UInt8.self).baseAddress
                        bitmap.num_grays = 256
                        bitmap.pixel_mode = UInt8(FT_PIXEL_MODE_GRAY.rawValue)
                        return FT_Outline_Get_Bitmap(renderer, &outline, &bitmap)
                    }
                }
            }
        }
        XCTAssertEqual(rasterStatus, 0)
        XCTAssertEqual(mask.withUnsafeBytes { Array($0) }, [127, 255, 127, 0])

        var pixels = [UInt32](repeating: 0, count: 4)
        var red = pixman_color_t(red: 65535, green: 0, blue: 0, alpha: 65535)
        let solid = try XCTUnwrap(pixman_image_create_solid_fill(&red))
        defer { pixman_image_unref(solid) }
        try mask.withUnsafeMutableBufferPointer { mask in
            let coverage = try XCTUnwrap(pixman_image_create_bits(PIXMAN_a8, 4, 1, mask.baseAddress, 4))
            defer { pixman_image_unref(coverage) }
            try pixels.withUnsafeMutableBufferPointer { pixels in
                let destination = try XCTUnwrap(pixman_image_create_bits(PIXMAN_a8b8g8r8, 4, 1, pixels.baseAddress, 16))
                defer { pixman_image_unref(destination) }
                pixman_image_composite32(PIXMAN_OP_OVER, solid, coverage, destination,
                                         0, 0, 0, 0, 0, 0, 4, 1)
            }
        }
        // RGBA bytes in little-endian memory (Linux x86_64 and arm64).
        XCTAssertEqual(pixels.withUnsafeBytes { Array($0) },
                       [127, 0, 0, 127, 255, 0, 0, 255, 127, 0, 0, 127, 0, 0, 0, 0])
    }
}
