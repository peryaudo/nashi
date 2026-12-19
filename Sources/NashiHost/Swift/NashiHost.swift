// SPDX-License-Identifier: Apache-2.0

import NashiRuntime
internal import CNashiPNG

public struct SessionImage {
    public let width: Int
    public let height: Int
    public let scale: Int
    public let rgba: [UInt8]

    // Width and height are in points; RGBA contains tightly packed, straight-alpha pixels.
    public init(width: Int, height: Int, scale: Int, rgba: [UInt8]) {
        self.width = width
        self.height = height
        self.scale = scale
        self.rgba = rgba
    }

    fileprivate func png() -> [UInt8]? {
        guard width > 0, height > 0, scale > 0 else { return nil }
        let (pixelWidth, widthOverflow) = width.multipliedReportingOverflow(by: scale)
        let (pixelHeight, heightOverflow) = height.multipliedReportingOverflow(by: scale)
        guard !widthOverflow, !heightOverflow,
              let w = UInt32(exactly: pixelWidth), let h = UInt32(exactly: pixelHeight) else { return nil }
        let (count, countOverflow) = pixelWidth.multipliedReportingOverflow(by: pixelHeight)
        let (bytes, bytesOverflow) = count.multipliedReportingOverflow(by: 4)
        guard !countOverflow, !bytesOverflow, bytes == rgba.count else { return nil }
        var image = png_image()
        image.version = UInt32(PNG_IMAGE_VERSION)
        image.width = w
        image.height = h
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
}

public typealias SessionRequestError = NashiRuntime.SessionRequestError

// Wire format: docs/spec/NashiHost/SessionRequests.md.
public final class SessionRequestServer {
    private let transport: SessionTransport

    public init?(tree: @escaping () -> String? = { nil },
                 screenshot: @escaping () -> SessionImage? = { nil }) throws {
        guard let transport = try SessionTransport(response: { request in
            switch request {
            case 1:
                guard let document = tree() else { return .failure("session provides no tree") }
                return .success(Array(document.utf8))
            case 2:
                guard let image = screenshot() else { return .failure("session provides no screenshot") }
                guard let png = image.png() else { return .failure("session provided an invalid RGBA image") }
                return .success(png)
            default: return .failure("unknown session request")
            }
        }) else { return nil }
        self.transport = transport
    }

    @discardableResult
    public func serveNextRequest(timeoutMilliseconds: Int32 = 0) throws -> Bool {
        try transport.serveNextRequest(timeoutMilliseconds: timeoutMilliseconds)
    }
}
