// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Run_late_answer_from_other_queue: @unchecked Sendable {
    var method = NSURLAuthenticationMethodHTTPBasic
    var proxy = false
    var proposedUser: String?
    var givenUser = "delegate"
    var persistence = URLCredential.Persistence.forSession
    var failures = 0
    var withResponse = false
    var senderHasOptionals = true
    var disposition = URLSession.AuthChallengeDisposition.useCredential
    var passCredential = true
    var hold = false
    var rounds = 1
    var limit = 40

    var given: URLCredential?
    var proposed: URLCredential?
    var space: URLProtectionSpace?
    var response: HTTPURLResponse?
    var sender: AnyObject?
    var made: [URLAuthenticationChallenge] = []
    var received: [URLAuthenticationChallenge] = []
    var held: [@Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void] = []
    var origin: Thread?
    var released = false
    var wantsDidCancel = false
    var recordsQueue = false

    private let lock = NSLock()
    private var delegateEntries: [String] = []
    private var senderEntries: [String] = []
    private var bytes = 0
    private var completion = "none"

    let finished = DispatchSemaphore(value: 0)
    let stopped = DispatchSemaphore(value: 0)
    let asked = DispatchSemaphore(value: 0)
    let cancelSent = DispatchSemaphore(value: 0)
    let done = DispatchSemaphore(value: 0)

    func queueNote(_ session: URLSession) -> String {
        guard recordsQueue else { return "" }
        return " onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue)
            + " onMainThread=" + String(Thread.isMainThread)
    }

    func noteDelegate(_ entry: String) {
        lock.lock()
        delegateEntries.append(entry)
        lock.unlock()
    }

    func noteSender(_ name: String, _ credential: URLCredential?, _ challenge: URLAuthenticationChallenge) {
        var entry = name + " user=" + (credential?.user ?? "nil")
        if let credential {
            entry += " isDelegateInstance=" + String(credential === given)
            entry += " isProposedInstance=" + String(credential === proposed)
        }
        entry += " sameChallenge=" + String(challenge === made.last)
        entry += " onClientThread=" + String(Thread.current === origin)
        lock.lock()
        senderEntries.append(entry)
        lock.unlock()
    }

    var senderCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return senderEntries.count
    }

    func addBytes(_ count: Int) {
        lock.lock()
        bytes += count
        lock.unlock()
    }

    func complete(_ error: (any Error)?) {
        lock.lock()
        completion = error.map { ($0 as NSError).domain + " " + String(($0 as NSError).code) } ?? "success"
        lock.unlock()
        done.signal()
    }

    func answer(_ handler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if hold {
            lock.lock()
            held.append(handler)
            lock.unlock()
            asked.signal()
        } else {
            handler(disposition, passCredential ? given : nil)
        }
    }

    func record(_ r: Recorder, _ label: String) {
        lock.lock()
        defer { lock.unlock() }
        r.record(label + ".delegate", delegateEntries)
        r.record(label + ".sender", senderEntries)
        r.record(label + ".completion", completion)
        r.record(label + ".bytes", bytes)
    }
}

private final class Sender_late_answer_from_other_queue: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    let run: Run_late_answer_from_other_queue

    init(_ run: Run_late_answer_from_other_queue) {
        self.run = run
    }

    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {
        run.noteSender("use", credential, challenge)
    }

    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {
        run.noteSender("continueWithoutCredential", nil, challenge)
    }

    func cancel(_ challenge: URLAuthenticationChallenge) {
        run.noteSender("cancel", nil, challenge)
    }

    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {
        run.noteSender("performDefaultHandling", nil, challenge)
    }

    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {
        run.noteSender("rejectProtectionSpaceAndContinue", nil, challenge)
    }
}

private final class Loader_late_answer_from_other_queue: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var current: Run_late_answer_from_other_queue?
    private var run: Run_late_answer_from_other_queue?
    private var ticks = 0
    private var total = 0
    private var settled = 0
    private var answered = 0
    private var sentCancel = false

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-challenge"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    private func challenge() {
        guard let run, let url = request.url else { return }
        let space: URLProtectionSpace
        if run.proxy {
            space = URLProtectionSpace(proxyHost: "proxy.invalid", port: 3128, type: NSURLProtectionSpaceHTTPProxy,
                                       realm: "gate", authenticationMethod: run.method)
        } else {
            space = URLProtectionSpace(host: "fixture.invalid", port: 443, protocol: NSURLProtectionSpaceHTTPS,
                                       realm: "gate", authenticationMethod: run.method)
        }
        run.space = space
        run.proposed = run.proposedUser.map { URLCredential(user: $0, password: "offered", persistence: .forSession) }
        var failure: HTTPURLResponse?
        var error: NSError?
        if run.withResponse {
            failure = HTTPURLResponse(url: url, statusCode: 401, httpVersion: "HTTP/1.1", headerFields: nil)
            error = NSError(domain: "ChallengeFixtureError", code: 7)
        }
        run.response = failure
        let sender: any URLAuthenticationChallengeSender = Sender_late_answer_from_other_queue(run)
        run.sender = sender as AnyObject
        let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: run.proposed,
            previousFailureCount: run.failures + run.made.count, failureResponse: failure, error: error, sender: sender)
        run.made.append(value)
        client?.urlProtocol(self, didReceive: value)
    }

    override func startLoading() {
        run = Self.current
        run?.origin = Thread.current
        challenge()
        let timer = Timer(timeInterval: 0.005, repeats: true) { timer in
            self.tick(timer)
        }
        RunLoop.current.add(timer, forMode: .common)
    }

    private func tick(_ timer: Timer) {
        guard let run else { return }
        ticks += 1
        total += 1
        if run.wantsDidCancel && !sentCancel, let value = run.made.last {
            sentCancel = true
            client?.urlProtocol(self, didCancel: value)
            run.cancelSent.signal()
        }
        if run.hold && !run.released && total < 100 {
            ticks = 0
            return
        }
        if run.senderCount > answered {
            settled += 1
        }
        guard settled >= 2 || ticks >= run.limit else { return }
        if settled >= 2 && run.made.count < run.rounds {
            ticks = 0
            settled = 0
            answered = run.senderCount
            challenge()
            return
        }
        timer.invalidate()
        if let url = request.url {
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                           headerFields: ["Content-Length": "2"])!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data("ok".utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        run.finished.signal()
    }

    override func stopLoading() {
        run?.stopped.signal()
    }
}

private final class Both_late_answer_from_other_queue: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_late_answer_from_other_queue
    let who: String

    init(_ run: Run_late_answer_from_other_queue, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        run.received.append(challenge)
        run.noteDelegate(who + " sessionMethod onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue)
            + (run.recordsQueue ? " onMainThread=" + String(Thread.isMainThread) : ""))
        run.answer(completionHandler)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        run.received.append(challenge)
        run.noteDelegate(who + " taskMethod onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue)
            + (run.recordsQueue ? " onMainThread=" + String(Thread.isMainThread) : ""))
        run.answer(completionHandler)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private final class AsyncSessionOnly_late_answer_from_other_queue: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_late_answer_from_other_queue
    let who: String

    init(_ run: Run_late_answer_from_other_queue, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession,
                    didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        run.received.append(challenge)
        run.noteDelegate(who + " asyncSessionMethod" + run.queueNote(session))
        return (run.disposition, run.passCredential ? run.given : nil)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private final class AsyncTaskOnly_late_answer_from_other_queue: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_late_answer_from_other_queue
    let who: String

    init(_ run: Run_late_answer_from_other_queue, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        run.received.append(challenge)
        run.noteDelegate(who + " asyncTaskMethod" + run.queueNote(session))
        return (run.disposition, run.passCredential ? run.given : nil)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private func load_late_answer_from_other_queue(_ r: Recorder, _ label: String, _ run: Run_late_answer_from_other_queue, delegate: (any URLSessionDelegate)?,
                     taskDelegate: (any URLSessionTaskDelegate)? = nil, handler: Bool = false,
                     queue: OperationQueue? = nil, whileAsked: ((URLSessionTask) -> Void)? = nil) {
    run.given = URLCredential(user: run.givenUser, password: "secret", persistence: run.persistence)
    Loader_late_answer_from_other_queue.current = run
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Loader_late_answer_from_other_queue.self]
    let session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: queue)
    let url = URL(string: "nashi-challenge://fixture.invalid/resource")!
    let task: URLSessionDataTask
    if handler {
        task = session.dataTask(with: url) { data, _, error in
            run.addBytes(data?.count ?? 0)
            run.complete(error)
        }
    } else {
        task = session.dataTask(with: url)
    }
    if let taskDelegate {
        task.delegate = taskDelegate
    }
    task.resume()
    whileAsked?(task)
    if queue != nil {
        // The queue may be the main one, so the wait has to keep the run loop going.
        ProbeRunLoop.run(until: { run.done.wait(timeout: .now()) == .success }, timeout: 0.3)
    } else if delegate == nil && taskDelegate == nil && !handler {
        if ProbeRunLoop.run(until: { task.state == .completed }, timeout: 0.5) {
            run.complete(task.error)
        }
    } else {
        _ = run.done.wait(timeout: .now() + .milliseconds(500))
    }
    _ = run.finished.wait(timeout: .now() + .milliseconds(500))
    _ = run.stopped.wait(timeout: .now() + .milliseconds(100))
    session.invalidateAndCancel()
    run.record(r, label)
}

func probe_Foundation_URLSessionChallenges_late_answer_from_other_queue(_ r: Recorder) {
    let useLater = Run_late_answer_from_other_queue()
    useLater.hold = true
    load_late_answer_from_other_queue(r, "useLater", useLater, delegate: Both_late_answer_from_other_queue(useLater)) { task in
        let asked = useLater.asked.wait(timeout: .now() + .milliseconds(300)) == .success
        r.record("useLater.asked", asked)
        r.record("useLater.stateWhileHeld", task.state.rawValue)
        r.record("useLater.senderCallsWhileHeld", useLater.senderCount)
        if let handler = useLater.held.first {
            DispatchQueue(label: "nashi.challenge.answer").async {
                handler(useLater.disposition, useLater.given)
                useLater.released = true
            }
        }
    }
    let defaultLater = Run_late_answer_from_other_queue()
    defaultLater.hold = true
    defaultLater.method = NSURLAuthenticationMethodNTLM
    load_late_answer_from_other_queue(r, "defaultLater", defaultLater, delegate: Both_late_answer_from_other_queue(defaultLater)) { task in
        let asked = defaultLater.asked.wait(timeout: .now() + .milliseconds(300)) == .success
        r.record("defaultLater.asked", asked)
        r.record("defaultLater.stateWhileHeld", task.state.rawValue)
        r.record("defaultLater.senderCallsWhileHeld", defaultLater.senderCount)
        if let handler = defaultLater.held.first {
            DispatchQueue(label: "nashi.challenge.answer").async {
                handler(.performDefaultHandling, nil)
                defaultLater.released = true
            }
        }
    }
    let ownQueueTask = Run_late_answer_from_other_queue()
    ownQueueTask.recordsQueue = true
    let ownQueueTaskQueue = OperationQueue()
    ownQueueTaskQueue.maxConcurrentOperationCount = 1
    load_late_answer_from_other_queue(r, "ownQueueTask", ownQueueTask, delegate: Both_late_answer_from_other_queue(ownQueueTask), queue: ownQueueTaskQueue)
    let ownQueueSession = Run_late_answer_from_other_queue()
    ownQueueSession.recordsQueue = true
    ownQueueSession.method = NSURLAuthenticationMethodNTLM
    let ownQueueSessionQueue = OperationQueue()
    ownQueueSessionQueue.maxConcurrentOperationCount = 1
    load_late_answer_from_other_queue(r, "ownQueueSession", ownQueueSession, delegate: Both_late_answer_from_other_queue(ownQueueSession), queue: ownQueueSessionQueue)
    let mainQueueTask = Run_late_answer_from_other_queue()
    mainQueueTask.recordsQueue = true
    load_late_answer_from_other_queue(r, "mainQueueTask", mainQueueTask, delegate: Both_late_answer_from_other_queue(mainQueueTask), queue: OperationQueue.main)
    let mainQueueSession = Run_late_answer_from_other_queue()
    mainQueueSession.recordsQueue = true
    mainQueueSession.method = NSURLAuthenticationMethodNTLM
    load_late_answer_from_other_queue(r, "mainQueueSession", mainQueueSession, delegate: Both_late_answer_from_other_queue(mainQueueSession), queue: OperationQueue.main)
    let ownQueueAsyncTask = Run_late_answer_from_other_queue()
    ownQueueAsyncTask.recordsQueue = true
    let ownQueueAsyncTaskQueue = OperationQueue()
    ownQueueAsyncTaskQueue.maxConcurrentOperationCount = 1
    load_late_answer_from_other_queue(r, "ownQueueAsyncTask", ownQueueAsyncTask, delegate: AsyncTaskOnly_late_answer_from_other_queue(ownQueueAsyncTask), queue: ownQueueAsyncTaskQueue)
    let ownQueueAsyncSession = Run_late_answer_from_other_queue()
    ownQueueAsyncSession.recordsQueue = true
    ownQueueAsyncSession.method = NSURLAuthenticationMethodNTLM
    let ownQueueAsyncSessionQueue = OperationQueue()
    ownQueueAsyncSessionQueue.maxConcurrentOperationCount = 1
    load_late_answer_from_other_queue(r, "ownQueueAsyncSession", ownQueueAsyncSession, delegate: AsyncSessionOnly_late_answer_from_other_queue(ownQueueAsyncSession), queue: ownQueueAsyncSessionQueue)
    let mainQueueAsyncTask = Run_late_answer_from_other_queue()
    mainQueueAsyncTask.recordsQueue = true
    load_late_answer_from_other_queue(r, "mainQueueAsyncTask", mainQueueAsyncTask, delegate: AsyncTaskOnly_late_answer_from_other_queue(mainQueueAsyncTask), queue: OperationQueue.main)
    let mainQueueAsyncSession = Run_late_answer_from_other_queue()
    mainQueueAsyncSession.recordsQueue = true
    mainQueueAsyncSession.method = NSURLAuthenticationMethodNTLM
    load_late_answer_from_other_queue(r, "mainQueueAsyncSession", mainQueueAsyncSession, delegate: AsyncSessionOnly_late_answer_from_other_queue(mainQueueAsyncSession), queue: OperationQueue.main)
}
