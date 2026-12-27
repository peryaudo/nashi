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

public enum SessionRequest {
    case tree, screenshot, elements
    case unobservedTree, clientTree
    case audio
    case tap(Double, Double)
    case focus(Double, Double)
    /// A finger that stays on the screen between the two requests.
    case fingerDown(Double, Double)
    case fingerUp(Double, Double)
    /// Asks whether a finger at the point would reach the app; nothing is touched.
    case reaches(Double, Double)
    case type(String)
    case background, foreground, terminate
    case appearance(dark: Bool)
    case orientation(landscape: Bool)
}

// Wire format: docs/spec/NashiHost/SessionRequests.md.
// The app owns this server and calls serveNextRequest on the thread that owns its UI.
public final class SessionTransport {
    public let listener: Int32
    private let directory: Int32
    private let response: (SessionRequest) -> SessionResponse
    /// Takes over a connection that asked for the live stream; without it the request is refused.
    public var live: ((Int32) -> Void)?
    /// The owner runs the main queue, so that the clock can answer when it has rested.
    public var drivesClock = false

    public static var isRequested: Bool { getenv("NASHI_SESSION_DIRECTORY") != nil }

    public init?(response: @escaping (SessionRequest) -> SessionResponse) throws {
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
        // A process that the app starts must not hold the connection open after the app has ended.
        guard fcntl(client, F_SETFD, FD_CLOEXEC) == 0 else { throw SessionRequestError.systemCall(errno) }
        var timeout = timeval(tv_sec: 2, tv_usec: 0)
        let timeoutSize = socklen_t(MemoryLayout<timeval>.size)
        guard setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &timeout, timeoutSize) == 0,
              setsockopt(client, SOL_SOCKET, SO_SNDTIMEO, &timeout, timeoutSize) == 0 else {
            throw SessionRequestError.systemCall(errno)
        }
        var request: UInt8 = 0
        guard recv(client, &request, 1, 0) == 1 else { return true }
        let decoded: SessionRequest
        switch request {
        case 1: decoded = .tree
        case 2: decoded = .screenshot
        case 5: decoded = .elements
        case 7: decoded = .unobservedTree
        case 8: decoded = .clientTree
        case 21: decoded = .audio
        case 9: decoded = .background
        case 10: decoded = .foreground
        case 11: decoded = .terminate
        case 15, 16: decoded = .appearance(dark: request == 16)
        case 12, 13: SessionNetwork.shared.answer(try duplicate(client), online: request == 13); return true
        case 17: decoded = .orientation(landscape: false)
        case 18: decoded = .orientation(landscape: true)
        case 19:
            // A program whose clock is the machine's is at rest as far as the clock goes.
            guard drivesClock, let clock = SessionClock.shared else {
                Self.sendResponse(client, status: 0, bytes: [])
                return true
            }
            let connection = try duplicate(client)
            clock.rest { Self.finish(connection, clock: clock, reporting: false) }
            return true
        case 20:
            guard let size = readBytes(client, count: 4) else {
                Self.sendResponse(client, status: 1, bytes: Array("incomplete input length".utf8))
                return true
            }
            let count = size.reduce(0) { ($0 << 8) | Int($1) }
            guard count > 0, count <= 64, let bytes = readBytes(client, count: count),
                  let text = String(validating: bytes, as: UTF8.self) else {
                Self.sendResponse(client, status: 1, bytes: Array("invalid clock payload".utf8))
                return true
            }
            guard drivesClock, let clock = SessionClock.shared else {
                Self.sendResponse(client, status: 1, bytes: Array("session provides no virtual clock".utf8))
                return true
            }
            guard let operation = ClockOperation(text) else {
                Self.sendResponse(client, status: 1, bytes: Array("invalid clock payload".utf8))
                return true
            }
            let connection = try duplicate(client)
            let done: @Sendable () -> Void = { Self.finish(connection, clock: clock, reporting: true) }
            switch operation {
            case .status: clock.rest(done)
            case .advance(let nanoseconds): clock.advance(by: nanoseconds, done)
            case .set(let seconds): clock.set(wall: seconds, done)
            case .mode(let mode): clock.setMode(mode, done)
            }
            return true
        case 14:
            guard let live else {
                Self.sendResponse(client, status: 1, bytes: Array("session provides no live stream".utf8))
                return true
            }
            live(try duplicate(client))
            return true
        case 3, 4, 6, 22, 23, 24:
            guard let size = readBytes(client, count: 4) else {
                Self.sendResponse(client, status: 1, bytes: Array("incomplete input length".utf8))
                return true
            }
            let count = size.reduce(0) { ($0 << 8) | Int($1) }
            guard count > 0, count <= 1_048_576,
                  let bytes = readBytes(client, count: count),
                  let text = String(validating: bytes, as: UTF8.self) else {
                Self.sendResponse(client, status: 1, bytes: Array("invalid input payload".utf8))
                return true
            }
            if request != 4 {
                let parts = text.split(separator: ",", omittingEmptySubsequences: false)
                guard parts.count == 2, let x = Double(parts[0]), let y = Double(parts[1]),
                      x.isFinite, y.isFinite else {
                    Self.sendResponse(client, status: 1, bytes: Array("invalid tap coordinates".utf8))
                    return true
                }
                switch request {
                case 3: decoded = .tap(x, y)
                case 6: decoded = .focus(x, y)
                case 22: decoded = .fingerDown(x, y)
                case 24: decoded = .reaches(x, y)
                default: decoded = .fingerUp(x, y)
                }
            } else {
                decoded = .type(text)
            }
        default:
            Self.sendResponse(client, status: 1, bytes: Array("unknown session request".utf8))
            return true
        }
        switch response(decoded) {
        case .success(let bytes): Self.sendResponse(client, status: 0, bytes: bytes)
        case .failure(let message): Self.sendResponse(client, status: 1, bytes: Array(message.utf8))
        }
        return true
    }

    private func duplicate(_ client: Int32) throws -> Int32 {
        let connection = fcntl(client, F_DUPFD_CLOEXEC, 0)
        guard connection >= 0 else { throw SessionRequestError.systemCall(errno) }
        return connection
    }

    /// Answers a request the clock kept waiting, and closes its connection.
    private static func finish(_ connection: Int32, clock: SessionClock, reporting: Bool) {
        let report = reporting ? "\(clock.mode.rawValue) \(clock.now().wall)" : ""
        sendResponse(connection, status: 0, bytes: Array(report.utf8))
        close(connection)
    }

    private func readBytes(_ client: Int32, count: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: count)
        let complete = bytes.withUnsafeMutableBytes { buffer in
            var offset = 0
            while offset < count {
                let received = recv(client, buffer.baseAddress!.advanced(by: offset), count - offset, 0)
                if received < 0 && errno == EINTR { continue }
                guard received > 0 else { return false }
                offset += received
            }
            return true
        }
        return complete ? bytes : nil
    }

    private static func sendResponse(_ client: Int32, status: UInt8, bytes: [UInt8]) {
        var length = UInt64(bytes.count).bigEndian
        let header = [status] + withUnsafeBytes(of: &length) { Array($0) }
        guard sendBytes(client, header) else { return }
        if sendBytes(client, bytes) { NashiCostParts.report() }
    }

    private static func sendBytes(_ client: Int32, _ bytes: [UInt8]) -> Bool {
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

/// The payload of a clock request: `status`, `advance <nanoseconds>`, `set <seconds since the
/// reference date>` or `mode <name>`.
private enum ClockOperation {
    case status
    case advance(Int64)
    case set(Double)
    case mode(SessionClock.Mode)

    init?(_ text: String) {
        let parts = text.split(separator: " ")
        switch (parts.first, parts.count) {
        case ("status", 1): self = .status
        case ("advance", 2):
            guard let nanoseconds = Int64(parts[1]), nanoseconds > 0, nanoseconds <= 366 * 86_400 * 1_000_000_000 else { return nil }
            self = .advance(nanoseconds)
        case ("set", 2):
            // 1970 to 2200, which the clock's nanoseconds hold.
            guard let seconds = Double(parts[1]), seconds >= -978_307_200, seconds < 6_279_000_000 else { return nil }
            self = .set(seconds)
        case ("mode", 2):
            guard let mode = SessionClock.Mode(rawValue: String(parts[1])) else { return nil }
            self = .mode(mode)
        default: return nil
        }
    }
}
#endif
