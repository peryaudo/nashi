// SPDX-License-Identifier: Apache-2.0

// What the app and the `nashi` command share: the files and the socket of
// docs/spec/UserNotifications/LocalNotifications.md, "Session files and socket".
import Foundation
internal import Dispatch
#if canImport(Glibc)
internal import Glibc
#endif

final class LocalNotificationSession: Sendable {
    struct Decision {
        var status: UNAuthorizationStatus
        var options: UInt
    }

    enum Command: UInt8 {
        case sync = 115  // "s"
        case find = 102  // "f"
        case tap = 116  // "t"
    }

    private let directory: String
    private let library: String
    private let launch: Date

    /// Nil in a process that no `nashi` session started.
    init?() {
        guard let directory = getenv("NASHI_SESSION_DIRECTORY").map({ String(cString: $0) }),
              let container = getenv("NASHI_DATA_CONTAINER").map({ String(cString: $0) }) else { return nil }
        self.directory = directory
        library = container + "/Library"
        // The command makes this link just before it starts the app.
        var status = stat()
        if lstat(directory + "/app", &status) == 0 {
            launch = Date(timeIntervalSince1970: Double(status.st_mtim.tv_sec) + Double(status.st_mtim.tv_nsec) / 1e9)
        } else {
            precondition(errno == ENOENT, "cannot read the session's launch time")
            launch = Date()
        }
    }

    /// The content of a regular file without its final newline, or nil where there is none.
    private func read(_ path: String) -> String? {
        var status = stat()
        if lstat(path, &status) != 0 {
            precondition(errno == ENOENT, "cannot examine \(path)")
            return nil
        }
        precondition(status.st_mode & S_IFMT == S_IFREG, "\(path) is not a regular file")
        guard let data = FileManager.default.contents(atPath: path),
              let text = String(data: data, encoding: .utf8) else { preconditionFailure("cannot read \(path)") }
        return text.hasSuffix("\n") ? String(text.dropLast()) : text
    }

    func now() -> Date {
        guard let text = read(directory + "/notification-clock") else { return launch }
        guard let advanced = Double(text), advanced.isFinite, advanced >= 0 else {
            preconditionFailure("malformed notification clock: \(text)")
        }
        return launch.addingTimeInterval(advanced)
    }

    private var answerPath: String { library + "/org.nashi.notification-answer" }
    private var decisionPath: String { library + "/org.nashi.notification-authorization" }

    /// The person's answer that no request has received yet: true for grant.
    func answer() -> Bool? {
        guard let text = read(answerPath) else { return nil }
        precondition(text == "grant" || text == "deny", "malformed notification answer: \(text)")
        return text == "grant"
    }

    func consumeAnswer() {
        precondition(unlink(answerPath) == 0 || errno == ENOENT, "cannot remove \(answerPath)")
    }

    func storedDecision() -> Decision? {
        guard let text = read(decisionPath) else { return nil }
        let parts = text.split(separator: " ")
        guard parts.count == 2, let raw = Int(parts[0]), let status = UNAuthorizationStatus(rawValue: raw),
              let options = UInt(parts[1]) else { preconditionFailure("malformed notification authorization: \(text)") }
        return Decision(status: status, options: options)
    }

    func store(_ decision: Decision) {
        do {
            try FileManager.default.createDirectory(atPath: library, withIntermediateDirectories: true)
            try Data("\(decision.status.rawValue) \(decision.options)\n".utf8)
                .write(to: URL(fileURLWithPath: decisionPath), options: .atomic)
        } catch {
            preconditionFailure("cannot store the notification authorization: \(error)")
        }
    }

    /// Answers the command's connections, one at a time, away from the main thread.
    func serve(_ handle: @escaping @Sendable (Command, String, @escaping @Sendable (String?) -> Void) -> Void) {
        let descriptor = open(directory, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW)
        precondition(descriptor >= 0, "cannot open the session directory")
        let listener = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue) | Int32(SOCK_CLOEXEC.rawValue), 0)
        precondition(listener >= 0, "cannot make the notification socket")
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        // Through the descriptor, so a deep directory keeps the address short.
        let path = "/proc/self/fd/\(descriptor)/notifications.sock"
        withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: path.utf8) }
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
        // A second process of the session finds the name taken and serves nothing.
        if bound != 0 && errno == EADDRINUSE {
            close(listener)
            close(descriptor)
            return
        }
        precondition(bound == 0 && listen(listener, 8) == 0, "cannot serve the notification socket")
        close(descriptor)
        DispatchQueue(label: "org.nashi.UserNotifications.session").async {
            while true {
                let client = accept(listener, nil, nil)
                if client < 0 {
                    precondition(errno == EINTR || errno == ECONNABORTED, "cannot accept a notification command")
                    continue
                }
                Self.answer(client, handle)
                close(client)
            }
        }
    }

    private static func answer(_ client: Int32,
                               _ handle: (Command, String, @escaping @Sendable (String?) -> Void) -> Void) {
        var timeout = timeval(tv_sec: 2, tv_usec: 0)
        guard setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size)) == 0 else { return }
        var bytes: [UInt8] = []
        var buffer = [UInt8](repeating: 0, count: 4096)
        while bytes.count <= 1_048_576 {
            let count = recv(client, &buffer, buffer.count, 0)
            if count < 0 && errno == EINTR { continue }
            if count < 0 { return }
            if count == 0 { break }
            bytes += buffer[0..<count]
        }
        var message: String?
        if bytes.count <= 1_048_576, let first = bytes.first, let command = Command(rawValue: first),
           let identifier = String(validating: bytes.dropFirst(), as: UTF8.self) {
            let done = DispatchSemaphore(value: 0)
            let result = Result()
            handle(command, identifier) {
                result.message = $0
                done.signal()
            }
            done.wait()
            message = result.message
        } else {
            message = "invalid notification command"
        }
        let response = [UInt8(message == nil ? 0 : 1)] + Array((message ?? "").utf8)
        _ = response.withUnsafeBytes { send(client, $0.baseAddress, $0.count, Int32(MSG_NOSIGNAL)) }
    }

    private final class Result: @unchecked Sendable {
        var message: String?
    }
}
