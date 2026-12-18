// SPDX-License-Identifier: Apache-2.0

import CNashiPNG
import Foundation
import XCTest

final class PNGTests: XCTestCase {
    func testRGBAImageRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let path = directory.appendingPathComponent("pixels.png").path
        let pixels: [UInt8] = [255, 0, 0, 255, 0, 255, 0, 128,
                               0, 0, 255, 0, 19, 43, 81, 192]
        var writer = png_image()
        writer.version = UInt32(PNG_IMAGE_VERSION)
        writer.width = 2
        writer.height = 2
        writer.format = UInt32(PNG_FORMAT_FLAG_COLOR | PNG_FORMAT_FLAG_ALPHA)
        defer { png_image_free(&writer) }
        let written = pixels.withUnsafeBytes { buffer in
            png_image_write_to_file(&writer, path, 0, buffer.baseAddress, 0, nil)
        }
        XCTAssertEqual(written, 1)
        let encoded = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertEqual(Array(encoded.prefix(8)), [137, 80, 78, 71, 13, 10, 26, 10])

        var reader = png_image()
        reader.version = UInt32(PNG_IMAGE_VERSION)
        defer { png_image_free(&reader) }
        XCTAssertEqual(png_image_begin_read_from_file(&reader, path), 1)
        XCTAssertEqual(reader.width, 2)
        XCTAssertEqual(reader.height, 2)
        reader.format = UInt32(PNG_FORMAT_FLAG_COLOR | PNG_FORMAT_FLAG_ALPHA)
        var decoded = [UInt8](repeating: 0, count: pixels.count)
        // The fixed-size buffer is safe only once the encoded dimensions are confirmed.
        guard reader.width == 2, reader.height == 2 else { return }
        let read = decoded.withUnsafeMutableBytes { buffer in
            png_image_finish_read(&reader, nil, buffer.baseAddress, 0, nil)
        }
        XCTAssertEqual(read, 1)
        XCTAssertEqual(decoded, pixels)
    }
}
