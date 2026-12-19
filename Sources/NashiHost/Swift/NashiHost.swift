// SPDX-License-Identifier: Apache-2.0

import Glibc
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

public enum SessionRequestError: Error {
    case systemCall(Int32)
}

// Wire format: docs/spec/NashiHost/SessionRequests.md.
// The app owns this server and calls serveNextRequest on the thread that owns its UI.
// Providers run synchronously on that thread, with nil indicating unavailable content.
public final class SessionRequestServer {
    private let listener: Int32
    private let directory: Int32
    private let tree: () -> String?
    private let screenshot: () -> SessionImage?

    public init?(tree: @escaping () -> String? = { nil },
                 screenshot: @escaping () -> SessionImage? = { nil }) throws {
        guard let path = getenv("NASHI_SESSION_DIRECTORY") else { return nil }
        let directory = open(path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW)
        guard directory >= 0 else { throw SessionRequestError.systemCall(errno) }
        let listener = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue) | Int32(SOCK_CLOEXEC.rawValue), 0)
        guard listener >= 0 else {
            let code = errno
            close(directory)
            throw SessionRequestError.systemCall(code)
        }
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        let socketPath = "/proc/self/fd/\(directory)/requests.sock"
        withUnsafeMutableBytes(of: &address.sun_path) { buffer in
            buffer.copyBytes(from: socketPath.utf8)
        }
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        guard bound == 0 else {
            let code = errno
            close(listener)
            close(directory)
            throw SessionRequestError.systemCall(code)
        }
        guard listen(listener, 8) == 0 else {
            let code = errno
            unlinkat(directory, "requests.sock", 0)
            close(listener)
            close(directory)
            throw SessionRequestError.systemCall(code)
        }
        self.listener = listener
        self.directory = directory
        self.tree = tree
        self.screenshot = screenshot
    }

    deinit {
        close(listener)
        unlinkat(directory, "requests.sock", 0)
        close(directory)
    }

    // A zero timeout polls without blocking. A negative timeout waits indefinitely.
    @discardableResult
    public func serveNextRequest(timeoutMilliseconds: Int32 = 0) throws -> Bool {
        var pending = pollfd(fd: listener, events: Int16(POLLIN), revents: 0)
        let ready = poll(&pending, 1, timeoutMilliseconds)
        if ready == 0 || (ready < 0 && errno == EINTR) { return false }
        guard ready > 0 else { throw SessionRequestError.systemCall(errno) }
        let client = accept(listener, nil, nil)
        guard client >= 0 else { throw SessionRequestError.systemCall(errno) }
        defer { close(client) }
        var timeout = timeval(tv_sec: 2, tv_usec: 0)
        let timeoutSize = socklen_t(MemoryLayout<timeval>.size)
        guard setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &timeout, timeoutSize) == 0,
              setsockopt(client, SOL_SOCKET, SO_SNDTIMEO, &timeout, timeoutSize) == 0 else {
            throw SessionRequestError.systemCall(errno)
        }
        var request: UInt8 = 0
        guard recv(client, &request, 1, 0) == 1 else { return true }
        switch request {
        case 1:
            if let document = tree() {
                sendResponse(client, status: 0, bytes: Array(document.utf8))
            } else {
                sendResponse(client, status: 1, bytes: Array("session provides no tree".utf8))
            }
        case 2:
            if let image = screenshot() {
                if let png = image.png() {
                    sendResponse(client, status: 0, bytes: png)
                } else {
                    sendResponse(client, status: 1, bytes: Array("session provided an invalid RGBA image".utf8))
                }
            } else {
                sendResponse(client, status: 1, bytes: Array("session provides no screenshot".utf8))
            }
        default:
            sendResponse(client, status: 1, bytes: Array("unknown session request".utf8))
        }
        return true
    }

    private func sendResponse(_ client: Int32, status: UInt8, bytes: [UInt8]) {
        var length = UInt64(bytes.count).bigEndian
        let header = [status] + withUnsafeBytes(of: &length) { Array($0) }
        guard sendBytes(client, header) else { return }
        _ = sendBytes(client, bytes)
    }

    private func sendBytes(_ client: Int32, _ bytes: [UInt8]) -> Bool {
        bytes.withUnsafeBytes { buffer in
            guard let base = buffer.baseAddress else { return bytes.isEmpty }
            var offset = 0
            while offset < buffer.count {
                let count = send(client, base.advanced(by: offset), buffer.count - offset, Int32(MSG_NOSIGNAL))
                if count < 0 && errno == EINTR { continue }
                guard count > 0 else { return false }
                offset += count
            }
            return true
        }
    }
}
