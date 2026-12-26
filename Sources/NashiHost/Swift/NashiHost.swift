// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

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
        return encodeSessionPNG(width: w, height: h, rgba: rgba)
    }
}

public typealias SessionRequestError = NashiRuntime.SessionRequestError

// Wire format: docs/spec/NashiHost/SessionRequests.md.
public final class SessionRequestServer {
    private let transport: SessionTransport

    public init?(tree: @escaping () -> String? = { nil },
                 screenshot: @escaping () -> SessionImage? = { nil },
                 tap: @escaping (Double, Double) -> Bool = { _, _ in false },
                 type: @escaping (String) -> Bool = { _ in false }) throws {
        guard let transport = try SessionTransport(response: { request in
            switch request {
            case .tree, .elements, .unobservedTree, .clientTree:
                guard let document = tree() else { return .failure("session provides no tree") }
                return .success(Array(document.utf8))
            case .screenshot:
                guard let image = screenshot() else { return .failure("session provides no screenshot") }
                guard let png = image.png() else { return .failure("session provided an invalid RGBA image") }
                return .success(png)
            case .tap(let x, let y), .focus(let x, let y):
                return tap(x, y) ? .success([]) : .failure("session rejected tap")
            case .type(let text):
                return type(text) ? .success([]) : .failure("session rejected text input")
            case .background, .foreground, .terminate:
                return .failure("session provides no life cycle")
            case .appearance:
                return .failure("session provides no appearance")
            case .orientation:
                return .failure("session provides no orientation")
            case .audio:
                return .failure("session provides no audio state")
            case .fingerDown, .fingerUp:
                return .failure("session provides no held touch")
            case .reaches:
                return .failure("session provides no live stream")
            @unknown default:
                return .failure("unknown session request")
            }
        }) else { return nil }
        self.transport = transport
    }

    @discardableResult
    public func serveNextRequest(timeoutMilliseconds: Int32 = 0) throws -> Bool {
        try transport.serveNextRequest(timeoutMilliseconds: timeoutMilliseconds)
    }
}
