// SPDX-License-Identifier: Apache-2.0
// The live stream of a session: docs/spec/NashiHost/SessionRequests.md, "Live stream".

#if canImport(Glibc)
import Dispatch
import Glibc

/// One finger of one client; clients number their fingers on their own.
public struct SessionFinger: Hashable, Sendable {
    public let client: Int
    public let number: UInt8

    public init(client: Int, number: UInt8) {
        self.client = client
        self.number = number
    }
}

@frozen public enum SessionTouchPhase: UInt8, Sendable {
    case began = 1, moved, ended, cancelled
}

@frozen public enum SessionKey: Sendable {
    case text(String)
    case deleteBackward
}

/// What clients send. Points are screen points; `time` is in seconds on the client's own clock, where it sends one.
@frozen public enum SessionInput: Sendable {
    case touch(SessionFinger, SessionTouchPhase, x: Double, y: Double, time: Double?)
    case key(down: Bool, SessionKey)
}

/// Straight-alpha RGBA, row-major from the upper left; `originX` and `originY` are the screen
/// point of the upper left pixel.
public struct SessionPicture: Sendable {
    public let width: UInt32, height: UInt32, scale: UInt32
    public let originX: Double, originY: Double
    public let rgba: [UInt8]

    public init(width: UInt32, height: UInt32, scale: UInt32, originX: Double, originY: Double, rgba: [UInt8]) {
        self.width = width
        self.height = height
        self.scale = scale
        self.originX = originX
        self.originY = originY
        self.rgba = rgba
    }

    fileprivate var header: [UInt8] {
        var bytes: [UInt8] = [1]
        for value in [width, height, scale] { withUnsafeBytes(of: value.bigEndian) { bytes += $0 } }
        for value in [originX, originY] { withUnsafeBytes(of: value.bitPattern.bigEndian) { bytes += $0 } }
        return bytes
    }

    fileprivate func matches(_ other: SessionPicture) -> Bool {
        width == other.width && height == other.height && scale == other.scale
            && originX == other.originX && originY == other.originY && rgba.count == other.rgba.count
            && rgba.withUnsafeBytes { mine in
                other.rgba.withUnsafeBytes { theirs in
                    mine.count == 0 || memcmp(mine.baseAddress!, theirs.baseAddress!, mine.count) == 0
                }
            }
    }
}

@frozen public enum SessionPictureResult: Sendable {
    /// There is nothing to show yet.
    case none
    case picture(SessionPicture)
    case failure(String)
}

/// Serves the live clients of a session on the main queue without ever waiting for one.
@MainActor
public final class SessionLive {
    private final class Client {
        let identifier: Int
        let descriptor: Int32
        var reading: DispatchSourceRead?
        /// Where the rest of a picture that did not go out at once is written, away from the main queue.
        lazy var writer = DispatchQueue(label: "nashi.live.send")
        var input: [UInt8] = []
        /// What is on its way; nothing else is sent until it has gone out.
        var output: [[UInt8]] = []
        var fingers: [UInt8: (x: Double, y: Double)] = [:]
        /// The client has asked for a picture and none has gone out since.
        var ready = true
        var seen = -1
        var sent: SessionPicture?
        var closed = false

        init(identifier: Int, descriptor: Int32) {
            self.identifier = identifier
            self.descriptor = descriptor
        }
    }

    // Far beyond any screen or gesture; within it, the arithmetic on points and times stays finite and fine.
    private static let numberLimit = 1_000_000.0

    private let picture: () -> SessionPictureResult
    private let deliver: (SessionInput) -> Void
    private var clients: [Int: Client] = [:]
    private var lastClient = 0
    private var generation = 0
    private var scheduled = false

    public init(picture: @escaping () -> SessionPictureResult, deliver: @escaping (SessionInput) -> Void) {
        self.picture = picture
        self.deliver = deliver
    }

    /// Takes over `descriptor`, a connected stream socket.
    public func add(_ descriptor: Int32) {
        lastClient += 1
        let client = Client(identifier: lastClient, descriptor: descriptor)
        clients[client.identifier] = client
        let source = DispatchSource.makeReadSource(fileDescriptor: descriptor, queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated { self?.receive(client) }
        }
        source.setCancelHandler { Glibc.close(descriptor) }
        client.reading = source
        source.resume()
        schedule()
    }

    public func pictureMayHaveChanged() {
        generation &+= 1
        schedule()
    }

    /// Cancels every finger that is down. The clients do not know of it, so their fingers stay down
    /// for the protocol, and the receiver drops what follows for them.
    public func cancelTouches() {
        for client in clients.values.sorted(by: { $0.identifier < $1.identifier }) { cancelFingers(of: client) }
    }

    private func cancelFingers(of client: Client) {
        let fingers = client.fingers
        for number in fingers.keys.sorted() {
            let place = fingers[number]!
            deliver(.touch(SessionFinger(client: client.identifier, number: number), .cancelled,
                           x: place.x, y: place.y, time: nil))
        }
    }

    private func close(_ client: Client) {
        guard !client.closed else { return }
        client.closed = true
        clients[client.identifier] = nil
        client.reading?.cancel()
        client.reading = nil
        // A writer waiting for room in the socket ends at this.
        if !client.output.isEmpty { shutdown(client.descriptor, Int32(SHUT_RDWR)) }
        client.output = []
        client.sent = nil
        cancelFingers(of: client)
        pictureMayHaveChanged()
    }

    private func reject(_ client: Client, _ diagnostic: String) {
        // Behind a picture half sent, an error message would be read as pixels.
        if client.output.isEmpty {
            var message: [UInt8] = [2]
            withUnsafeBytes(of: UInt32(diagnostic.utf8.count).bigEndian) { message += $0 }
            message += diagnostic.utf8
            _ = message.withUnsafeBytes {
                send(client.descriptor, $0.baseAddress, $0.count, Int32(MSG_NOSIGNAL) | Int32(MSG_DONTWAIT))
            }
        }
        close(client)
    }

    private func receive(_ client: Client) {
        guard !client.closed else { return }
        var buffer = [UInt8](repeating: 0, count: 4096)
        let count = buffer.withUnsafeMutableBytes { recv(client.descriptor, $0.baseAddress, $0.count, Int32(MSG_DONTWAIT)) }
        if count < 0 && (errno == EAGAIN || errno == EINTR) { return }
        guard count > 0 else { return close(client) }
        client.input += buffer[..<count]
        while !client.closed, let used = consume(client) {
            client.input.removeFirst(min(used, client.input.count))
        }
    }

    /// Carries out the first whole message and returns its length, or nil while it is incomplete.
    private func consume(_ client: Client) -> Int? {
        let input = client.input
        guard let kind = input.first else { return nil }
        switch kind {
        case 1:
            client.ready = true
            schedule()
            return 1
        case 2, 4:
            // Type 4 is type 2 with the client's time behind it.
            let size = kind == 4 ? 27 : 19
            guard input.count >= size else { return nil }
            func number(at start: Int) -> Double {
                Double(bitPattern: input[start..<(start + 8)].reduce(0) { ($0 << 8) | UInt64($1) })
            }
            func isValid(_ value: Double) -> Bool { value.isFinite && abs(value) <= Self.numberLimit }
            let x = number(at: 3), y = number(at: 11)
            let time = kind == 4 ? number(at: 19) : nil
            guard let phase = SessionTouchPhase(rawValue: input[1]) else {
                reject(client, "unknown touch phase")
                return size
            }
            let finger = input[2]
            guard isValid(x), isValid(y) else {
                reject(client, "invalid touch coordinates")
                return size
            }
            guard time.map(isValid) ?? true else {
                reject(client, "invalid touch time")
                return size
            }
            guard (client.fingers[finger] == nil) == (phase == .began) else {
                reject(client, phase == .began ? "finger is already down" : "finger is not down")
                return size
            }
            client.fingers[finger] = phase == .ended || phase == .cancelled ? nil : (x, y)
            deliver(.touch(SessionFinger(client: client.identifier, number: finger), phase, x: x, y: y, time: time))
            pictureMayHaveChanged()
            return size
        case 3:
            guard input.count >= 4 else { return nil }
            let length = Int(input[2]) << 8 | Int(input[3])
            guard input[1] == 1 || input[1] == 2 else {
                reject(client, "unknown key action")
                return 4
            }
            guard length > 0, length <= 1024 else {
                reject(client, "invalid key payload")
                return 4
            }
            guard input.count >= 4 + length else { return nil }
            guard let text = String(validating: input[4..<(4 + length)], as: UTF8.self) else {
                reject(client, "invalid key payload")
                return 4 + length
            }
            deliver(.key(down: input[1] == 1, text == "\u{8}" ? .deleteBackward : .text(text)))
            pictureMayHaveChanged()
            return 4 + length
        default:
            reject(client, "unknown live message")
            return 1
        }
    }

    private var waiting: [Client] {
        clients.values.filter { $0.ready && $0.output.isEmpty && $0.seen != generation }
            .sorted { $0.identifier < $1.identifier }
    }

    private func schedule() {
        guard !scheduled, !waiting.isEmpty else { return }
        scheduled = true
        DispatchQueue.main.async { [weak self] in
            MainActor.assumeIsolated { self?.sendPictures() }
        }
    }

    private func sendPictures() {
        scheduled = false
        let takers = waiting
        guard !takers.isEmpty else { return }
        let shown = generation
        switch picture() {
        case .none:
            for client in takers { client.seen = shown }
        case .failure(let diagnostic):
            for client in takers where !client.closed { reject(client, diagnostic) }
        case .picture(let picture):
            // One drawing is for every client, so that none holds an older one than another.
            for client in clients.values.sorted(by: { $0.identifier < $1.identifier }) where !client.closed {
                if client.sent?.matches(picture) == true {
                    client.seen = shown
                } else if client.ready && client.output.isEmpty {
                    client.seen = shown
                    client.sent = picture
                    client.ready = false
                    client.output = [picture.header, picture.rgba]
                    write(client)
                } else {
                    client.seen = -1
                }
            }
        }
        schedule()
    }

    /// Sends `client.output`. The pieces a socket takes are far smaller than a picture, and a piece sent
    /// from the main queue would wait behind every frame drawn there, so a thread of the client's own
    /// writes what does not go at once.
    private func write(_ client: Client) {
        // A descriptor of its own, which `close` cannot give to another file under the writer.
        let descriptor = fcntl(client.descriptor, F_DUPFD_CLOEXEC, 0)
        guard descriptor >= 0 else { return close(client) }
        let chunks = client.output, identifier = client.identifier
        client.writer.async { [weak self] in
            let sent = Self.writeAll(chunks, to: descriptor)
            Glibc.close(descriptor)
            DispatchQueue.main.async { [weak self] in
                MainActor.assumeIsolated { self?.wrote(identifier, sent) }
            }
        }
    }

    private func wrote(_ identifier: Int, _ sent: Bool) {
        // A client that was closed meanwhile is no longer listed.
        guard let client = clients[identifier] else { return }
        guard sent else { return close(client) }
        client.output = []
        schedule()
    }

    /// All of `chunks`, waiting for room as long as the other end takes to make it.
    private nonisolated static func writeAll(_ chunks: [[UInt8]], to descriptor: Int32) -> Bool {
        for chunk in chunks {
            let complete = chunk.withUnsafeBytes { bytes -> Bool in
                var written = 0
                while written < bytes.count {
                    let count = send(descriptor, bytes.baseAddress!.advanced(by: written), bytes.count - written,
                                           Int32(MSG_NOSIGNAL) | Int32(MSG_DONTWAIT))
                    if count > 0 {
                        written += count
                    } else if count < 0 && errno == EAGAIN {
                        var room = pollfd(fd: descriptor, events: Int16(POLLOUT), revents: 0)
                        if poll(&room, 1, -1) < 0 && errno != EINTR { return false }
                    } else if !(count < 0 && errno == EINTR) {
                        return false
                    }
                }
                return true
            }
            guard complete else { return false }
        }
        return true
    }
}
#endif
