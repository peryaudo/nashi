// SPDX-License-Identifier: Apache-2.0

#if canImport(Glibc)
import Glibc

public enum SessionResponse {
    case success([UInt8])
    case failure(String)
}

public enum SessionRequestError: Error {
    case systemCall(Int32)
}

// Wire format: docs/spec/NashiHost/SessionRequests.md.
// The app owns this server and calls serveNextRequest on the thread that owns its UI.
// Providers run synchronously on that thread, with nil indicating unavailable content.
public final class SessionTransport {
    public let listener: Int32
    private let directory: Int32
    private let response: (UInt8) -> SessionResponse

    public init?(response: @escaping (UInt8) -> SessionResponse) throws {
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
        self.response = response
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
        switch response(request) {
        case .success(let bytes): sendResponse(client, status: 0, bytes: bytes)
        case .failure(let message): sendResponse(client, status: 1, bytes: Array(message.utf8))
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
#endif
