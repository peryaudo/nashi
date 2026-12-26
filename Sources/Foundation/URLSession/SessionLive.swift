// SPDX-License-Identifier: Apache-2.0
// The loads that reach a server, when the run allows them: `nashi run --network live`
// (docs/spec/Foundation/URLSessionLive.md).

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
import Dispatch
internal import CNashiCurl
internal import NashiRuntime
internal import Synchronization

/// Whether this run may send requests to a server. The launcher sets NASHI_NETWORK.
internal enum LiveNetwork {
    static let allowed: Bool = {
        switch ProcessInfo.processInfo.environment["NASHI_NETWORK"] {
        case nil, "stub": return false
        case "live": return true
        case let value?: preconditionFailure("NASHI_NETWORK must be stub or live, not \(value)")
        }
    }()

    static func carries(_ url: URL) -> Bool {
        guard allowed, let scheme = url.scheme?.lowercased(), let host = url.host, !host.isEmpty else { return false }
        return scheme == "http" || scheme == "https"
    }

    static func sameOrigin(_ first: URL, _ second: URL) -> Bool {
        first.scheme?.lowercased() == second.scheme?.lowercased() && first.host == second.host
            && first.port == second.port
    }

    /// Whether a field of this name is not to follow a task to another origin.
    static func isCredential(_ field: String) -> Bool {
        ["authorization", "cookie"].contains(field.lowercased())
    }

    /// The seconds after which a timeout ends a load, or nil when it never does.
    static func deadline(_ seconds: TimeInterval, _ member: String) -> TimeInterval? {
        guard seconds > 0 else { nashiUnimplemented(member) }
        return seconds < 1_000_000_000 ? seconds : nil
    }

    /// Queues `item` at `deadline` of the machine's time, in which a server answers.
    static func schedule(_ item: DispatchWorkItem, on queue: DispatchQueue, at deadline: DispatchTime) {
        nashiAfterMachineTime(deadline) { queue.async(execute: item) }
    }

    static func error(_ code: URLError.Code, url: URL?, description: String? = nil) -> URLError {
        var info: [String: Any] = [:]
        if let url {
            info[NSURLErrorFailingURLErrorKey] = url
            info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString
        }
        if let description, !description.isEmpty { info[NSLocalizedDescriptionKey] = description }
        return URLError(code, userInfo: info)
    }
}

/// One request to a server: the wait for the network, the server trust challenge, the exchange
/// on a thread of its own, and the request timeout. Its events go to the transfer through
/// `client`, as a protocol's do. Everything but `perform` and what it calls runs on the
/// session's work queue.
internal final class LiveLoad: @unchecked Sendable {
    private let session: URLSession
    private let task: URLSessionTask
    private let request: URLRequest
    private let url: URL
    private let client: SessionProtocolClient
    private let isAwaitingDelegate: @Sendable () -> Bool
    private let stopped = Atomic<Bool>(false)
    private var observer: Int?
    private var online = true
    private var waiting = false
    private var started = false
    private var ended = false
    private var timer: DispatchWorkItem?

    init(session: URLSession, task: URLSessionTask, request: URLRequest, url: URL,
         client: SessionProtocolClient, isAwaitingDelegate: @escaping @Sendable () -> Bool) {
        self.session = session
        self.task = task
        self.request = request
        self.url = url
        self.client = client
        self.isAwaitingDelegate = isAwaitingDelegate
    }

    func start() {
        guard session.settings.connectionProxyDictionary == nil else {
            nashiUnimplemented("URLSessionConfiguration.connectionProxyDictionary")
        }
        if let cached = cachedAnswer() { return client.submit(cached) }
        observer = SessionNetwork.shared.observe({ [weak self] online, delivery in
            guard let self else { return }
            self.session.work.async(group: delivery) { self.networkChanged(online) }
        }, initial: { self.online = $0 })
        if online {
            connect()
        } else if session.settings.waitsForConnectivity {
            waiting = true
            announceWait()
        } else {
            fail(.notConnectedToInternet)
        }
    }

    func cancel() {
        end()
        stopped.store(true, ordering: .releasing)
    }

    private func end() {
        ended = true
        timer?.cancel()
        timer = nil
        if let observer { SessionNetwork.shared.removeObserver(observer) }
        observer = nil
    }

    private func fail(_ code: URLError.Code, description: String? = nil) {
        guard !ended else { return }
        cancel()
        client.submit(.failure(LiveNetwork.error(code, url: url, description: description)))
    }

    private func networkChanged(_ isOnline: Bool) {
        guard !ended, online != isOnline else { return }
        online = isOnline
        if !isOnline {
            if !waiting { fail(.networkConnectionLost) }
        } else if waiting {
            waiting = false
            connect()
        }
    }

    private func announceWait() {
        let announce = task.delegate?.urlSession(_:taskIsWaitingForConnectivity:)
            ?? (session.delegate as? any URLSessionTaskDelegate)?.urlSession(_:taskIsWaitingForConnectivity:)
        guard let announce else { return }
        let session = session, task = task
        session.deliver { announce(session, task) }
    }

    /// What the request's cache policy answers without the server.
    private func cachedAnswer() -> SessionTransfer.Event? {
        var policy = request.cachePolicy
        if policy == .useProtocolCachePolicy { policy = session.settings.requestCachePolicy }
        guard policy == .returnCacheDataElseLoad || policy == .returnCacheDataDontLoad else { return nil }
        if request.httpMethod ?? "GET" == "GET",
           let cached = session.settings.urlCache?.cachedResponse(for: request) {
            return .cached(cached)
        }
        if policy == .returnCacheDataElseLoad { return nil }
        return .failure(LiveNetwork.error(.resourceUnavailable, url: url))
    }

    /// Asks the delegate about the server before anything is sent to it, then sends.
    private func connect() {
        guard url.scheme?.lowercased() == "https" else { return send() }
        let space = URLProtectionSpace(host: url.host ?? "", port: url.port ?? 443, protocol: "https",
                                       realm: nil, authenticationMethod: NSURLAuthenticationMethodServerTrust)
        guard let delegate = ChallengeDelegate(for: space, task: task, session: session.delegate) else {
            return send()
        }
        let challenge = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
                                                   previousFailureCount: 0, failureResponse: nil, error: nil,
                                                   sender: SessionChallengeSender()).delegateCopy()
        let flag = OnceFlag()
        let session = session, task = task
        let answer: ChallengeDelegate.Answer = { [self] disposition, _ in
            guard flag.first() else { return }
            session.work.async {
                guard !self.ended else { return }
                switch disposition {
                case .cancelAuthenticationChallenge: task.cancel()
                // There is no SecTrust to build a credential from, so each of these leaves the
                // certificate check as it is.
                case .useCredential, .performDefaultHandling, .rejectProtectionSpace: self.send()
                default: break
                }
            }
        }
        session.deliver { delegate.ask(session, challenge, answer) }
    }

    private func send() {
        guard !ended, !started else { return }
        started = true
        rearm()
        let thread = Thread { self.perform() }
        thread.start()
    }

    // MARK: The request timeout

    private func rearm() {
        timer?.cancel()
        timer = nil
        guard !ended, started else { return }
        let seconds = request.explicitTimeout ?? session.settings.timeoutIntervalForRequest
        guard let deadline = LiveNetwork.deadline(seconds, "URLRequest.timeoutInterval") else { return }
        let item = DispatchWorkItem { [weak self] in
            guard let self, !self.ended else { return }
            // A suspended task, or one whose delegate has yet to answer, is not waiting for data.
            let idle = self.task.status.withLock { $0.suspensionCount == 0 }
            if idle && !self.isAwaitingDelegate() { self.fail(.timedOut) } else { self.rearm() }
        }
        timer = item
        LiveNetwork.schedule(item, on: session.work, at: nashiMachineNow() + deadline)
    }

    private func active() {
        session.work.async { if !self.ended { self.rearm() } }
    }

    // MARK: The exchange, on its own thread

    private struct Head {
        var version = ""
        var status = 0
        var fields: [(name: String, value: String)] = []
    }

    private var head = Head()
    private var response: HTTPURLResponse?
    private var redirect: (request: URLRequest, body: Data)?
    private var body: Data?

    private func perform() {
        var method = request.httpMethod ?? "GET"
        if method.isEmpty { method = "GET" }
        body = request.httpBody
        if body == nil, let stream = request.httpBodyStream {
            guard let read = Self.read(stream) else { return finish(.failure(LiveNetwork.error(.requestBodyStreamExhausted, url: url))) }
            body = read
        }
        if body == nil && ["POST", "PUT", "PATCH"].contains(method) { body = Data() }
        var lines: [String] = []
        for (name, value) in outgoingFields() {
            guard Self.isToken(name), !value.utf8.contains(where: { $0 == 0 || $0 == 10 || $0 == 13 }) else {
                return finish(.failure(LiveNetwork.error(.badURL, url: url, description: "Invalid header field \(name)")))
            }
            lines.append(value.isEmpty ? "\(name);" : "\(name): \(value)")
        }
        guard Self.isToken(method) else {
            return finish(.failure(LiveNetwork.error(.badURL, url: url, description: "Invalid method \(method)")))
        }

        let strings = [url.absoluteString, method] + lines
        let copies: [UnsafeMutablePointer<CChar>] = strings.map { strdup($0)! }
        defer { copies.forEach { free($0) } }
        let headers = copies.dropFirst(2).map { Optional(UnsafePointer($0)) }
        let bytes = body.map { [UInt8]($0) }
        let certificates = ProcessInfo.processInfo.environment["NASHI_NETWORK_CA_FILE"]
        var message = [CChar](repeating: 0, count: 256)

        var outcome = NASHI_CURL_FAILED
        headers.withUnsafeBufferPointer { headerLines in
            (bytes ?? []).withUnsafeBufferPointer { bodyBytes in
                // A body of no bytes still needs an address.
                var nothing: UInt8 = 0
                withUnsafeMutablePointer(to: &nothing) { empty in
                    Self.withOptionalCString(certificates) { certificates in
                        var native = nashi_curl_request(
                            url: copies[0], method: copies[1], headers: headerLines.baseAddress,
                            header_count: headerLines.count,
                            body: bytes == nil ? nil : bodyBytes.baseAddress ?? UnsafePointer(empty),
                            body_length: Int64(bodyBytes.count), certificates: certificates,
                            context: Unmanaged.passUnretained(self).toOpaque(),
                            header: { context, line, length in
                                LiveLoad.of(context).headerLine(UnsafeBufferPointer(start: line, count: length))
                            },
                            received: { context, bytes, length in
                                LiveLoad.of(context).received(Data(bytes: bytes!, count: length))
                            },
                            sent: { context, total in LiveLoad.of(context).sent(total) },
                            cancelled: { context in LiveLoad.of(context).stopped.load(ordering: .acquiring) })
                        outcome = nashi_curl_perform(&native, &message, message.count)
                    }
                }
            }
        }
        exchangeEnded(outcome, message: String(decoding: message.prefix { $0 != 0 }.map(UInt8.init(bitPattern:)), as: UTF8.self))
    }

    private static func of(_ context: UnsafeMutableRawPointer?) -> LiveLoad {
        Unmanaged<LiveLoad>.fromOpaque(context!).takeUnretainedValue()
    }

    private static func withOptionalCString(_ string: String?, _ body: (UnsafePointer<CChar>?) -> Void) {
        if let string { string.withCString { body($0) } } else { body(nil) }
    }

    private static func isToken(_ text: String) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy { $0 > 32 && $0 < 127 && !"\"(),/:;<=>?@[\\]{}".utf8.contains($0) }
    }

    private static func read(_ stream: InputStream) -> Data? {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 65_536)
        while true {
            let count = stream.read(&buffer, maxLength: buffer.count)
            if count == 0 { return data }
            if count < 0 { return nil }
            data.append(contentsOf: buffer[0..<count])
        }
    }

    private func outgoingFields() -> [(String, String)] {
        var fields = (request.allHTTPHeaderFields ?? [:]).sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
        if session.settings.httpShouldSetCookies, request.httpShouldHandleCookies,
           request.value(forHTTPHeaderField: "Cookie") == nil,
           let cookies = session.settings.httpCookieStorage?.cookies(for: url) {
            fields += HTTPCookie.requestHeaderFields(with: cookies).map { ($0.key, $0.value) }
        }
        return fields
    }

    private func headerLine(_ raw: UnsafeBufferPointer<UInt8>) {
        // Lines after the body are trailers, which no response holds.
        guard response == nil else { return }
        var bytes = raw[...]
        while let last = bytes.last, last == 10 || last == 13 { bytes = bytes.dropLast() }
        // Field bytes are read as ISO 8859-1, which gives each byte a character.
        let line = String(String.UnicodeScalarView(bytes.map { Unicode.Scalar($0) }))
        active()
        if line.hasPrefix("HTTP/") {
            let parts = line.split(separator: " ", maxSplits: 2)
            head = Head(version: String(parts.first ?? ""), status: parts.count > 1 ? Int(parts[1]) ?? 0 : 0)
        } else if line.isEmpty {
            if head.status >= 200 { headReceived() }
        } else if let colon = line.firstIndex(of: ":") {
            let name = String(line[..<colon])
            let value = line[line.index(after: colon)...].trimmingCharacters(in: CharacterSet(charactersIn: " \t"))
            if let index = head.fields.firstIndex(where: { $0.name.lowercased() == name.lowercased() }) {
                head.fields[index].value += ", " + value
            } else {
                head.fields.append((name, value))
            }
        }
    }

    private func headReceived() {
        var fields: [String: String] = [:]
        for (name, value) in head.fields { fields[name] = value }
        guard let response = HTTPURLResponse(url: url, statusCode: head.status, httpVersion: head.version,
                                             headerFields: fields) else { return }
        self.response = response
        storeCookies(response)
        refuseAuthentication(response)
        if let next = redirected(by: response) {
            redirect = (next, Data())
            return
        }
        let storable = request.httpMethod ?? "GET" == "GET"
            && response.value(forHTTPHeaderField: "Cache-Control")?.lowercased().contains("no-store") != true
        client.submit(.response(response, storable ? .allowed : .notAllowed))
    }

    private func storeCookies(_ response: HTTPURLResponse) {
        let settings = session.settings
        guard settings.httpShouldSetCookies, request.httpShouldHandleCookies,
              settings.httpCookieAcceptPolicy != .never, let storage = settings.httpCookieStorage,
              let field = response.value(forHTTPHeaderField: "Set-Cookie") else { return }
        let cookies = HTTPCookie.cookies(withResponseHeaderFields: ["Set-Cookie": field], for: url)
        let document = settings.httpCookieAcceptPolicy == .always ? nil : request.mainDocumentURL ?? url
        // The storage posts its change on the run loop of the thread that changes it.
        let url = url
        session.protocolThread.sync { storage.setCookies(cookies, for: url, mainDocumentURL: document) }
    }

    /// Challenges of a server's 401 are not built. A delegate that would be asked must not be
    /// passed over.
    private func refuseAuthentication(_ response: HTTPURLResponse) {
        guard response.statusCode == 401,
              let field = response.value(forHTTPHeaderField: "WWW-Authenticate")?.lowercased(),
              ["basic", "digest", "ntlm", "negotiate"].contains(where: field.hasPrefix) else { return }
        let space = URLProtectionSpace(host: url.host ?? "", port: url.port ?? 80, protocol: url.scheme,
                                       realm: nil, authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
        if ChallengeDelegate(for: space, task: task, session: session.delegate) != nil {
            nashiUnimplemented("URLSession HTTP authentication challenge")
        }
    }

    private func redirected(by response: HTTPURLResponse) -> URLRequest? {
        let status = response.statusCode
        guard [301, 302, 303, 307, 308].contains(status),
              let location = response.value(forHTTPHeaderField: "Location"),
              let target = URL(string: location, relativeTo: url)?.absoluteURL else { return nil }
        var next = request
        next.url = target
        let method = request.httpMethod ?? "GET"
        next.httpBodyStream = nil
        if status == 303 && method != "HEAD" || (status == 301 || status == 302) && method == "POST" {
            next.httpMethod = "GET"
            next.httpBody = nil
            next.setValue(nil, forHTTPHeaderField: "Content-Type")
            next.setValue(nil, forHTTPHeaderField: "Content-Length")
        } else {
            next.httpBody = request.httpBody == nil && request.httpBodyStream == nil ? nil : body
        }
        if !LiveNetwork.sameOrigin(url, target) {
            next.setValue(nil, forHTTPHeaderField: "Authorization")
            next.setValue(nil, forHTTPHeaderField: "Cookie")
        }
        return next
    }

    private func received(_ data: Data) {
        active()
        if redirect != nil { redirect?.body.append(data) } else { client.submit(.data(data)) }
    }

    private func sent(_ total: Int64) {
        active()
        client.submit(.sent(total))
    }

    private func exchangeEnded(_ outcome: nashi_curl_end, message: String) {
        let code: URLError.Code
        switch outcome {
        case NASHI_CURL_DONE:
            guard let response else { return finish(.failure(LiveNetwork.error(.badServerResponse, url: url))) }
            if let redirect { return finish(.serverRedirect(redirect.request, response, redirect.body)) }
            return finish(.finish)
        case NASHI_CURL_CANCELLED: return
        case NASHI_CURL_BAD_URL: code = .badURL
        case NASHI_CURL_UNKNOWN_HOST: code = .cannotFindHost
        case NASHI_CURL_CANNOT_CONNECT: code = .cannotConnectToHost
        case NASHI_CURL_CONNECTION_LOST: code = .networkConnectionLost
        case NASHI_CURL_BAD_RESPONSE: code = .cannotParseResponse
        case NASHI_CURL_BAD_CONTENT_ENCODING: code = .cannotDecodeContentData
        case NASHI_CURL_TLS_FAILED: code = .secureConnectionFailed
        case NASHI_CURL_CERTIFICATE_UNTRUSTED: code = .serverCertificateUntrusted
        case NASHI_CURL_CERTIFICATE_EXPIRED: code = .serverCertificateHasBadDate
        case NASHI_CURL_CERTIFICATE_NOT_YET_VALID: code = .serverCertificateNotYetValid
        case NASHI_CURL_CERTIFICATE_UNKNOWN_ROOT: code = .serverCertificateHasUnknownRoot
        case NASHI_CURL_BAD_CERTIFICATE_FILE: code = .secureConnectionFailed
        default: code = .unknown
        }
        finish(.failure(LiveNetwork.error(code, url: url, description: message)))
    }

    /// The exchange is over: nothing more times it out or takes the network from it.
    private func finish(_ event: SessionTransfer.Event) {
        session.work.async {
            guard !self.ended else { return }
            self.end()
            self.client.submit(event)
        }
    }
}

private final class OnceFlag: Sendable {
    private let answered = Mutex(false)

    /// True for the first call only.
    func first() -> Bool {
        answered.withLock {
            defer { $0 = true }
            return !$0
        }
    }
}
