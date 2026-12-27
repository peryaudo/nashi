// SPDX-License-Identifier: Apache-2.0

#if canImport(CNashiPNG)
internal import CNashiPNG

// SessionRequests.md: tightly packed, straight-alpha RGBA from the upper left.
public func encodeSessionPNG(width: UInt32, height: UInt32, rgba: [UInt8]) -> [UInt8]? {
    let cost = NashiCostParts.begin(.png)
    defer { NashiCostParts.end(cost) }
    let (pixels, overflow) = Int(width).multipliedReportingOverflow(by: Int(height))
    let (bytes, byteOverflow) = pixels.multipliedReportingOverflow(by: 4)
    guard width > 0, height > 0, !overflow, !byteOverflow, bytes == rgba.count else { return nil }
    var image = png_image()
    image.version = UInt32(PNG_IMAGE_VERSION)
    image.width = width
    image.height = height
    image.format = UInt32(PNG_FORMAT_FLAG_COLOR | PNG_FORMAT_FLAG_ALPHA)
    defer { png_image_free(&image) }
    return rgba.withUnsafeBytes { pixels in
        var size: Int = 0
        guard png_image_write_to_memory(&image, nil, &size, 0, pixels.baseAddress, 0, nil) == 1 else {
            return nil
        }
        var encoded = [UInt8](repeating: 0, count: size)
        let written = encoded.withUnsafeMutableBytes {
            png_image_write_to_memory(&image, $0.baseAddress, &size, 0, pixels.baseAddress, 0, nil)
        }
        return written == 1 ? Array(encoded.prefix(size)) : nil
    }
}
#endif
