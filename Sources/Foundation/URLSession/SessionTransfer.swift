// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
import Dispatch
internal import NashiRuntime
internal import Synchronization

// The launcher supplies a private snapshot (NetworkStub.md).
private enum NetworkFixtures {
    struct Fixture: Decodable, Sendable {
        let status: Int
        let headers: [String: String]
        let body: Data
    }

    private static let fixtures: Result<[String: [String: Fixture]], any Error>? = {
        guard let path = ProcessInfo.processInfo.environment["NASHI_NETWORK_FIXTURES"] else { return nil }
        return Result {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            return try JSONDecoder().decode([String: [String: Fixture]].self, from: data)
        }
    }()

    static var enabled: Bool { fixtures != nil }

    /// The injected response of the request; a failure when there is none.
    static func load(url: URL?, method: String) throws -> Fixture {
        guard let fixture = try find(url: url, method: method) else {
            throw failure(url: url, description: "No network fixture for \(method) \(url?.absoluteString ?? "<missing URL>")")
        }
        return fixture
    }

    static func find(url: URL?, method: String) throws -> Fixture? {
        let name = url?.absoluteString ?? "<missing URL>"
        let fixture: Fixture?
        do {
            fixture = try fixtures?.get()[name]?[method]
        } catch {
            throw failure(url: url, description: "Cannot read network fixtures for \(method) \(name): \(error)")
        }
        return fixture
    }

    private static func failure(url: URL?, description: String) -> URLError {
        var info: [String: Any] = [NSLocalizedDescriptionKey: description]
        if let url {
            info[NSURLErrorFailingURLErrorKey] = url
            info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString
        }
        return URLError(.resourceUnavailable, userInfo: info)
    }
}

// FoundationEssentials exposes this dynamic hook for remote Data reads.
extension Data {
    @_dynamicReplacement(for: init(_contentsOfRemote:options:))
    internal init(nashiContentsOfRemote url: URL, options: ReadingOptions) throws {
        guard NetworkFixtures.enabled else {
            try self.init(_contentsOfRemote: url, options: options)
            return
        }
        self = try NetworkFixtures.load(url: url, method: "GET").body
    }
}

/// The session worker owns protocol instances, queued events, and delegate decisions.
internal final class SessionTransfer: @unchecked Sendable {

    enum Body {
        case request
        case data(Data?)
        case file(URL)
        case streamed
        case invalidDownloadResume
        case invalidUploadResume
    }

    enum Handler {
        case data(@Sendable (Data?, URLResponse?, (any Error)?) -> Void)
        case download(@Sendable (URL?, URLResponse?, (any Error)?) -> Void, keepFile: Bool = false)
    }

    enum Event: Sendable {
        case response(URLResponse, URLCache.StoragePolicy)
        case data(Data)
        case finish
        case failure(any Error)
        case redirect(URLRequest, URLResponse)
        case cached(CachedURLResponse)
        case challenge(URLAuthenticationChallenge)
        /// A server's redirect and its body, which the task gets when the redirect is refused.
        case serverRedirect(URLRequest, HTTPURLResponse, Data)
        /// The body bytes sent to a server so far.
        case sent(Int64)
    }

    private let session: URLSession
    private let bodySource: Body
    private var handler: Handler?
    private weak var task: URLSessionTask?
    private weak var originalTask: URLSessionTask?
    private var convertedToDownload = false
    private var loader: URLProtocol?
    private var client: SessionProtocolClient?
    private var pending: ArraySlice<Event> = []
    private var deliveryScheduled = false
    private var bytes = Data()
    private var undelivered = Data()
    private var awaitingDecision = false
    private var policy: URLCache.StoragePolicy = .notAllowed
    private var downloadFile: URL?
    private var redirects = 0
    private var live: LiveLoad?
    private var resourceTimer: DispatchWorkItem?
    /// Where the resource limit of a live load lies on the machine's clock.
    private var resourceDeadline: DispatchTime?
    private var refusedRedirect: (response: HTTPURLResponse, body: Data)?
    /// A server has redirected the task to another scheme, host or port.
    private var leftOrigin = false

    init(session: URLSession, body: Body, handler: Handler?) {
        self.session = session
        bodySource = body
        self.handler = handler
    }

    deinit {
        if let downloadFile { try? FileManager.default.removeItem(at: downloadFile) }
    }

    func resume(_ task: URLSessionTask) {
        let start: Bool = task.status.withLock {
            guard $0.suspensionCount == 0, $0.state != .completed, $0.state != .canceling else { return false }
            let start = !$0.started
            $0.started = true
            if start { $0.state = .running }
            return start
        }
        if start {
            self.task = task
            session.activate(task)
            prepare(task)
        } else {
            drain()
            scheduleDataDelivery()
        }
    }

    func cancel(_ task: URLSessionTask) {
        if let active = self.task, active !== task {
            active.cancel()
            return
        }
        complete(task, error: urlError(.cancelled, task: task))
    }

    private func prepare(_ task: URLSessionTask) {
        guard session.settings.identifier == nil || NetworkFixtures.enabled else {
            nashiUnimplemented("URLSessionTask.resume()")
        }
        guard var request = task.currentRequest else {
            complete(task, error: urlError(.unsupportedURL, task: task))
            return
        }
        switch bodySource {
        case .request, .invalidDownloadResume, .invalidUploadResume:
            break
        case .data(let data):
            if let data { request.httpBodyStream = InputStream(data: data) }
        case .file(let url):
            guard url.isFileURL, let data = try? Data(contentsOf: url) else {
                complete(task, error: urlError(.fileDoesNotExist, task: task))
                return
            }
            request.httpBodyStream = InputStream(data: data)
        case .streamed:
            let getStream = task.delegate?.urlSession(_:task:needNewBodyStream:)
                ?? (session.delegate as? any URLSessionTaskDelegate)?.urlSession(_:task:needNewBodyStream:)
            if let getStream {
                let original = request
                session.deliver {
                    getStream(self.session, task) { stream in
                        self.session.work.async {
                            var request = original
                            request.httpBodyStream = stream
                            self.startLoader(task, request: request)
                        }
                    }
                }
                return
            }
        }
        startLoader(task, request: request)
    }

    private func startLoader(_ task: URLSessionTask, request original: URLRequest) {
        guard task.state != .canceling && task.state != .completed else { return }
        var request = original
        for (key, value) in session.settings.httpAdditionalHeaders ?? [:] {
            guard let key = key as? String, request.value(forHTTPHeaderField: key) == nil,
                  !(leftOrigin && LiveNetwork.isCredential(key)) else { continue }
            request.setValue(value as? String, forHTTPHeaderField: key)
        }
        task.status.withLock { $0.currentRequest = request }

        if NetworkFixtures.enabled {
            // Fixture mode owns all loads, including sessions with custom protocols. In a live run
            // it owns only those it has a response for.
            let url = request.url
            let method = request.httpMethod ?? "GET"
            do {
                if let fixture = try LiveNetwork.allowed
                    ? NetworkFixtures.find(url: url, method: method)
                    : NetworkFixtures.load(url: url, method: method) {
                    if let url,
                       let response = HTTPURLResponse(url: url, statusCode: fixture.status,
                                                      httpVersion: "HTTP/1.1", headerFields: fixture.headers) {
                        task.status.withLock { $0.expectedToSend = 0 }
                        pending.append(contentsOf: [.response(response, .notAllowed), .data(fixture.body), .finish])
                        drain()
                        return
                    }
                    complete(task, error: urlError(.badServerResponse, task: task))
                    return
                }
            } catch {
                complete(task, error: error)
                return
            }
        }

        // Only a live run's unanswered request brings a background session this far, and no
        // foreground load stands in for its transfer.
        guard session.settings.identifier == nil else { nashiUnimplemented("URLSessionTask.resume()") }

        guard let type = session.loadingProtocols.first(where: { $0.canInit(with: task) }) else {
            if let url = request.url, LiveNetwork.carries(url) {
                startLive(task, request: request, url: url)
            } else {
                complete(task, error: urlError(.unsupportedURL, task: task))
            }
            return
        }
        let canonical = type.canonicalRequest(for: request)
        let client = SessionProtocolClient(self)
        let cached = session.settings.urlCache?.cachedResponse(for: canonical)
        guard let loader = type.instantiate(for: task, request: canonical, client: client,
                                            cachedResponse: cached) else {
            complete(task, error: urlError(.unsupportedURL, task: task))
            return
        }
        task.status.withLock { $0.expectedToSend = 0 }
        self.client = client
        self.loader = loader
        session.protocolThread.sync { loader.startLoading() }
    }

    private func startLive(_ task: URLSessionTask, request: URLRequest, url: URL) {
        startResourceTimer(task)
        if request.value(forHTTPHeaderField: "Content-Length") == nil, let length = bodyLength(of: request) {
            task.status.withLock { $0.expectedToSend = length }
        }
        let client = SessionProtocolClient(self)
        let load = LiveLoad(session: session, task: task, request: request, url: url, client: client,
                            isAwaitingDelegate: { self.awaitingDecision })
        self.client = client
        live = load
        load.start()
    }

    /// The length of the body this request sends, or nil when only its stream knows it.
    private func bodyLength(of request: URLRequest) -> Int64? {
        if let body = request.httpBody { return Int64(body.count) }
        if request.httpBodyStream == nil { return 0 }
        switch bodySource {
        case .data(let data):
            return data.map { Int64($0.count) }
        case .file(let file):
            return ((try? FileManager.default.attributesOfItem(atPath: file.path))?[.size] as? NSNumber)?.int64Value
        default:
            return nil
        }
    }

    /// The limit on the whole load, its waits and redirects included.
    private func startResourceTimer(_ task: URLSessionTask) {
        guard resourceTimer == nil,
              let limit = LiveNetwork.deadline(session.settings.timeoutIntervalForResource,
                                                  "URLSessionConfiguration.timeoutIntervalForResource")
        else { return }
        let item = DispatchWorkItem { [weak self] in
            guard let self, let current = self.task else { return }
            self.complete(current, error: self.urlError(.timedOut, task: current))
        }
        resourceTimer = item
        let deadline = DispatchTime.now() + limit
        resourceDeadline = deadline
        LiveNetwork.schedule(item, on: session.work, at: deadline)
    }

    /// Whether the resource limit has passed, whether or not its timer has been handled.
    private var isPastResourceLimit: Bool {
        resourceDeadline.map { DispatchTime.now() >= $0 } ?? false
    }

    private func sent(_ total: Int64, task: URLSessionTask) {
        let previous = task.status.withLock {
            let previous = $0.sent
            $0.sent = total
            return previous
        }
        task.updateProgress()
        let report = task.delegate?.urlSession(_:task:didSendBodyData:totalBytesSent:totalBytesExpectedToSend:)
            ?? (session.delegate as? any URLSessionTaskDelegate)?
            .urlSession(_:task:didSendBodyData:totalBytesSent:totalBytesExpectedToSend:)
        if let report {
            session.deliver {
                report(self.session, task, total - previous, total, task.countOfBytesExpectedToSend)
            }
        }
    }

    private func stop(_ loader: URLProtocol?) {
        guard let loader else { return }
        session.protocolThread.sync { loader.stopLoading() }
    }

    fileprivate func submit(_ event: Event, from client: SessionProtocolClient) {
        session.work.async {
            guard self.client === client else { return }
            self.pending.append(event)
            self.drain()
        }
    }

    private func drain() {
        guard let task, !awaitingDecision, !pending.isEmpty || hasDeliverableData(for: task) else { return }
        // After a suspended load resumes, it becomes running when it has work to service.
        let running = task.status.withLock {
            guard $0.suspensionCount == 0 else { return false }
            if $0.state == .suspended { $0.state = .running }
            return $0.state == .running
        }
        guard running else { return }
        while !pending.isEmpty, !awaitingDecision, self.task?.state == .running {
            guard let task = self.task else { return }
            if isPastResourceLimit { return complete(task, error: urlError(.timedOut, task: task)) }
            switch pending.removeFirst() {
            case .response(let response, let policy):
                received(response, policy: policy, task: task)
            case .data(let data):
                bytes.append(data)
                undelivered.append(data)
                if handler != nil {
                    record(data, task: task)
                } else {
                    scheduleDataDelivery()
                }
            case .finish:
                finish(task)
            case .failure(let error):
                deliverData(task)
                complete(task, error: error)
            case .redirect(let request, let response):
                redirect(task, to: request, response: response)
            case .cached(let cached):
                received(cached.response, policy: .notAllowed, task: task)
                pending.insert(contentsOf: [.data(cached.data), .finish], at: pending.startIndex)
            case .challenge(let challenge):
                received(challenge, task: task)
            case .serverRedirect(let request, let response, let body):
                refusedRedirect = (response, body)
                redirect(task, to: request, response: response)
            case .sent(let total):
                sent(total, task: task)
            }
        }
        if pending.isEmpty { pending = [] }
    }

    private func record(_ data: Data, task: URLSessionTask) {
        task.status.withLock {
            $0.received += Int64(data.count)
            $0.deliveries += 1
        }
        task.updateProgress()
    }

    private func hasDeliverableData(for task: URLSessionTask) -> Bool {
        let expectedLength = task.countOfBytesExpectedToReceive
        return handler == nil && !undelivered.isEmpty
            && (!isSniffed(task.response) || bytes.count >= 512
                || expectedLength >= 0 && Int64(bytes.count) >= expectedLength)
            && (task is URLSessionDownloadTask || task.prefersIncrementalDelivery)
    }

    /// Whether a body of this response is held for 512 bytes or its advertised length before
    /// the delegate sees it (docs/spec/Foundation/URLSession.md, "Delivery before the end").
    private func isSniffed(_ response: URLResponse?) -> Bool {
        guard let response = response as? HTTPURLResponse else {
            return (response?.mimeType ?? "application/octet-stream").lowercased() == "application/octet-stream"
        }
        if response.value(forHTTPHeaderField: "X-Content-Type-Options")?.lowercased() == "nosniff" { return false }
        guard response.value(forHTTPHeaderField: "Content-Type") != nil else { return true }
        switch response.mimeType?.lowercased() {
        case "text/plain", "image/bmp", "image/gif", "image/jpeg", "image/png":
            return true
        default:
            return false
        }
    }

    private func scheduleDataDelivery() {
        guard let task, !deliveryScheduled, hasDeliverableData(for: task) else { return }
        deliveryScheduled = true
        session.work.async {
            self.deliveryScheduled = false
            if let task = self.task, task.state == .running && !self.awaitingDecision {
                self.deliverData(task)
            }
        }
    }

    private func received(_ incoming: URLResponse, policy: URLCache.StoragePolicy, task: URLSessionTask) {
        let response = incoming.sessionCopy()
        task.status.withLock { $0.response = response }
        task.updateProgress()
        self.policy = policy
        guard handler == nil, let dataTask = task as? URLSessionDataTask,
              let receive = (task.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:didReceive:completionHandler:)
                ?? (session.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:didReceive:completionHandler:) else { return }
        awaitingDecision = true
        task.status.withLock {
            $0.awaitingResponseDisposition = true
            $0.state = .suspended
        }
        session.deliver {
            receive(self.session, dataTask, response) { disposition in
                self.session.work.async { self.allow(disposition, task: dataTask) }
            }
        }
    }

    private func allow(_ disposition: URLSession.ResponseDisposition, task: URLSessionDataTask) {
        guard awaitingDecision, self.task === task, task.state == .suspended else { return }
        if disposition == .cancel {
            task.cancel()
            return
        }
        var next: URLSessionTask = task
        if disposition == .becomeDownload {
            let download = URLSessionDownloadTask()
            download.owner = session
            download.transfer = self
            download.taskIdentifier = task.taskIdentifier
            download.originalRequest = task.originalRequest
            let status = task.status.withLock { $0 }
            download.status.withLock {
                $0 = status
                $0.incremental = false
            }
            originalTask = task
            convertedToDownload = true
            self.task = download
            session.activate(download)
            next = download
            let becameDownload = (task.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:didBecome:)
                ?? (session.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:didBecome:)
            if let becameDownload {
                session.deliver { becameDownload(self.session, task, download) }
            }
        } else if disposition != .allow {
            nashiUnimplemented("URLSession.ResponseDisposition")
        }
        next.status.withLock {
            $0.awaitingResponseDisposition = false
            if $0.state == .suspended && $0.suspensionCount == 0 { $0.state = .running }
        }
        awaitingDecision = false
        drain()
        scheduleDataDelivery()
    }

    private func deliverData(_ task: URLSessionTask) {
        guard !undelivered.isEmpty, handler == nil else { return }
        let data = undelivered
        undelivered = Data()
        record(data, task: task)
        if let download = task as? URLSessionDownloadTask {
            let write = (task.delegate as? any URLSessionDownloadDelegate)?
                .urlSession(_:downloadTask:didWriteData:totalBytesWritten:totalBytesExpectedToWrite:)
                ?? (session.delegate as? any URLSessionDownloadDelegate)?
                .urlSession(_:downloadTask:didWriteData:totalBytesWritten:totalBytesExpectedToWrite:)
            if let write {
                session.deliver {
                    write(self.session, download, Int64(data.count), download.countOfBytesReceived,
                          download.countOfBytesExpectedToReceive)
                }
            }
        } else if let dataTask = task as? URLSessionDataTask {
            let receive = (task.delegate as? any URLSessionDataDelegate)?.urlSession(_:dataTask:didReceive:)
                ?? (session.delegate as? any URLSessionDataDelegate)?.urlSession(_:dataTask:didReceive:)
            if let receive { session.deliver { receive(self.session, dataTask, data) } }
        }
    }

    private func finish(_ task: URLSessionTask) {
        deliverData(task)
        guard task.state != .canceling else { return }
        if let download = task as? URLSessionDownloadTask {
            finishDownload(download)
            return
        }
        if policy != .notAllowed, let cache = session.settings.urlCache,
           let response = task.response, let request = task.currentRequest {
            let proposed = CachedURLResponse(response: response, data: bytes, storagePolicy: policy)
            let decide = (task.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:willCacheResponse:completionHandler:)
                ?? (session.delegate as? any URLSessionDataDelegate)?
                .urlSession(_:dataTask:willCacheResponse:completionHandler:)
            if handler == nil, let decide, let dataTask = task as? URLSessionDataTask {
                awaitingDecision = true
                session.deliver {
                    decide(self.session, dataTask, proposed) { result in
                        self.session.work.async {
                            guard self.awaitingDecision, task.state != .completed && task.state != .canceling else { return }
                            self.awaitingDecision = false
                            if self.isPastResourceLimit {
                                return self.complete(task, error: self.urlError(.timedOut, task: task))
                            }
                            if let result { cache.storeCachedResponse(result, for: dataTask) }
                            self.complete(task)
                        }
                    }
                }
                return
            }
            if let dataTask = task as? URLSessionDataTask {
                cache.storeCachedResponse(proposed, for: dataTask)
            } else {
                cache.storeCachedResponse(proposed, for: request)
            }
        }
        complete(task)
    }

    private func finishDownload(_ task: URLSessionDownloadTask) {
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathExtension("tmp")
        do {
            try bytes.write(to: file, options: .withoutOverwriting)
        } catch {
            complete(task, error: error)
            return
        }
        task.status.withLock { $0.transferred = true }
        task.updateProgress()
        if handler == nil {
            downloadFile = file
            let target = (task.delegate as? any URLSessionDownloadDelegate)
                ?? (session.delegate as? any URLSessionDownloadDelegate)
            if let target {
                session.deliver { target.urlSession(self.session, downloadTask: task, didFinishDownloadingTo: file) }
            }
            if convertedToDownload {
                try? FileManager.default.removeItem(at: file)
                downloadFile = nil
            }
        }
        complete(task, file: file)
    }

    private func redirect(_ task: URLSessionTask, to request: URLRequest, response: URLResponse) {
        // URLResponse.md D17 records the documented limit of 16 redirects.
        guard redirects < 16 else {
            complete(task, error: urlError(.httpTooManyRedirects, task: task))
            return
        }
        redirects += 1
        guard let response = response as? HTTPURLResponse else {
            complete(task, error: urlError(.badServerResponse, task: task))
            return
        }
        let decide = task.delegate?.urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)
            ?? (session.delegate as? any URLSessionTaskDelegate)?
            .urlSession(_:task:willPerformHTTPRedirection:newRequest:completionHandler:)
        awaitingDecision = true
        if let decide {
            session.deliver {
                decide(self.session, task, response, request) { request in
                    self.session.work.async { self.continueRedirect(task, request: request) }
                }
            }
        } else {
            continueRedirect(task, request: request)
        }
    }

    private func continueRedirect(_ task: URLSessionTask, request: URLRequest?) {
        guard awaitingDecision, task.state != .canceling, task.state != .completed else { return }
        awaitingDecision = false
        let refused = refusedRedirect
        refusedRedirect = nil
        if let request {
            if refused != nil, let source = task.currentRequest?.url, let target = request.url,
               !LiveNetwork.sameOrigin(source, target) {
                leftOrigin = true
            }
            // The next load counts its own bytes from nothing.
            task.status.withLock { $0.sent = 0 }
            let previous = loader
            loader = nil
            live?.cancel()
            live = nil
            client = nil
            pending.removeAll()
            stop(previous)
            startLoader(task, request: request)
        } else {
            if let refused {
                pending.append(contentsOf: [.response(refused.response, .notAllowed), .data(refused.body), .finish])
            }
            drain()
        }
    }

    private func received(_ challenge: URLAuthenticationChallenge, task: URLSessionTask) {
        let reply = ChallengeReply(thread: session.protocolThread)
        let answering = client
        let delegate = ChallengeDelegate(for: challenge.protectionSpace, task: task,
                                         session: session.delegate)
        guard let delegate else {
            reply.answerByDefault(challenge)
            return
        }
        let given = challenge.delegateCopy()
        // A handler may be called from any thread; only its first call counts.
        let answered = Mutex(false)
        let answer: @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void = { disposition, credential in
            guard answered.withLock({ let first = !$0; $0 = true; return first }) else { return }
            self.session.work.async {
                guard self.client === answering, task.state != .canceling, task.state != .completed else { return }
                if disposition == .cancelAuthenticationChallenge {
                    task.cancel()
                } else {
                    reply.answer(challenge, disposition: disposition, credential: credential)
                }
            }
        }
        session.deliver { delegate.ask(self.session, given, answer) }
    }

    private func complete(_ task: URLSessionTask, error: (any Error)? = nil, file: URL? = nil) {
        let completed = task.status.withLock {
            guard $0.state != .completed else { return false }
            if $0.state == .canceling && (error as? URLError)?.code != .cancelled { return false }
            $0.error = error
            $0.state = .completed
            if error == nil { $0.transferred = true }
            return true
        }
        guard completed else { return }
        task.updateProgress()
        originalTask?.status.withLock { $0.state = .completed; $0.error = error }
        let finishedLoader = loader
        loader = nil
        live?.cancel()
        live = nil
        resourceTimer?.cancel()
        resourceTimer = nil
        client = nil
        pending.removeAll()
        stop(finishedLoader)
        let reported = error.map { reportedError($0, task: task) }
        let response = task.response
        let callback = handler
        handler = nil
        defer { bytes = Data(); undelivered = Data() }
        switch callback {
        case .data(let completion):
            let result = error == nil ? bytes : nil
            session.deliver { completion(result, response, reported) }
        case .download(let completion, let keepFile):
            session.deliver { completion(file, response, reported) }
            if let file, !keepFile { try? FileManager.default.removeItem(at: file) }
        case nil:
            let finish = task.delegate?.urlSession(_:task:didCompleteWithError:)
                ?? (session.delegate as? any URLSessionTaskDelegate)?.urlSession(_:task:didCompleteWithError:)
            if let finish { session.deliver { finish(self.session, task, reported) } }
        }
        session.retire(task)
    }

    private func urlError(_ code: URLError.Code, task: URLSessionTask) -> URLError {
        var info: [String: Any] = [:]
        if let url = task.currentRequest?.url {
            info[NSURLErrorFailingURLErrorKey] = url
            info[NSURLErrorFailingURLStringErrorKey] = url.absoluteString
        }
        if code == .cancelled { info[NSLocalizedDescriptionKey] = "cancelled" }
        return URLError(code, userInfo: info)
    }

    private func reportedError(_ error: any Error, task: URLSessionTask) -> NSError {
        let error = error as NSError
        var info = error.userInfo
        let label = __NSCFString(task.description)
        info["_NSURLErrorFailingURLSessionTaskErrorKey"] = label
        info["_NSURLErrorRelatedURLSessionTaskErrorKey"] = __NSSingleObjectArrayI(label)
        return NSError(domain: error.domain, code: error.code, userInfo: info)
    }
}

internal final class SessionProtocolClient: NSObject, URLProtocolClient, @unchecked Sendable {
    private weak var transfer: SessionTransfer?

    init(_ transfer: SessionTransfer) {
        self.transfer = transfer
        super.init()
    }

    func submit(_ event: SessionTransfer.Event) {
        transfer?.submit(event, from: self)
    }

    func urlProtocol(_ loader: URLProtocol, didReceive response: URLResponse,
                     cacheStoragePolicy policy: URLCache.StoragePolicy) {
        transfer?.submit(.response(response, policy), from: self)
    }

    func urlProtocol(_ loader: URLProtocol, didLoad data: Data) {
        transfer?.submit(.data(data), from: self)
    }

    func urlProtocolDidFinishLoading(_ loader: URLProtocol) {
        transfer?.submit(.finish, from: self)
    }

    func urlProtocol(_ loader: URLProtocol, didFailWithError error: any Error) {
        transfer?.submit(.failure(error), from: self)
    }

    func urlProtocol(_ loader: URLProtocol, wasRedirectedTo request: URLRequest, redirectResponse: URLResponse) {
        transfer?.submit(.redirect(request, redirectResponse), from: self)
    }

    func urlProtocol(_ loader: URLProtocol, cachedResponseIsValid cachedResponse: CachedURLResponse) {
        transfer?.submit(.cached(cachedResponse), from: self)
    }

    func urlProtocol(_ loader: URLProtocol, didReceive challenge: URLAuthenticationChallenge) {
        transfer?.submit(.challenge(challenge), from: self)
    }

    // A delegate that answers afterwards still reaches the sender, and it is asked nothing
    // more (docs/spec/Foundation/URLSessionChallenges.md, U15), so there is nothing to withdraw.
    func urlProtocol(_ loader: URLProtocol, didCancel challenge: URLAuthenticationChallenge) {}
}


// The callback error carries an NSString label, with the concrete class observed in
// the task error identity probes.
@objc(__NSCFString)
private final class __NSCFString: NSString {
    private var text = ""

    convenience init(_ text: String) {
        self.init()
        self.text = text
    }

    override var length: Int { text.utf16.count }

    override func character(at index: Int) -> unichar {
        text.utf16[text.utf16.index(text.utf16.startIndex, offsetBy: index)]
    }
}


@objc(__NSSingleObjectArrayI)
private final class __NSSingleObjectArrayI: NSArray {
    private var element: NSString!

    convenience init(_ element: NSString) {
        self.init()
        self.element = element
    }

    override var count: Int { 1 }

    override func object(at index: Int) -> Any {
        precondition(index == 0, "Array index out of bounds")
        return element!
    }
}
