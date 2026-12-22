// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Run_use_password_credential: @unchecked Sendable {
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
    var fromDispatchQueue = false
    var runsLoopAfterSend = false
    var loading: Thread?
    let releaseCaller = DispatchSemaphore(value: 0)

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
        if fromDispatchQueue {
            entry += " onLoadingThread=" + String(Thread.current === loading)
        }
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

private final class Sender_use_password_credential: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    let run: Run_use_password_credential

    init(_ run: Run_use_password_credential) {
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

private final class Loader_use_password_credential: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var current: Run_use_password_credential?
    private var run: Run_use_password_credential?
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
        let sender: any URLAuthenticationChallengeSender = Sender_use_password_credential(run)
        run.sender = sender as AnyObject
        let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: run.proposed,
            previousFailureCount: run.failures + run.made.count, failureResponse: failure, error: error, sender: sender)
        run.made.append(value)
        if run.fromDispatchQueue {
            run.loading = Thread.current
            DispatchQueue.global().async {
                run.origin = Thread.current
                self.client?.urlProtocol(self, didReceive: value)
                if run.runsLoopAfterSend {
                    ProbeRunLoop.run(until: { run.senderCount > 0 }, timeout: 0.15)
                }
                // The calling thread stays taken, so that no other work can run on it.
                _ = run.releaseCaller.wait(timeout: .now() + .milliseconds(800))
            }
            return
        }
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

private final class Both_use_password_credential: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_use_password_credential
    let who: String

    init(_ run: Run_use_password_credential, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        run.received.append(challenge)
        run.noteDelegate(who + " sessionMethod onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue))
        run.answer(completionHandler)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        run.received.append(challenge)
        run.noteDelegate(who + " taskMethod onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue))
        run.answer(completionHandler)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private final class Plain_use_password_credential: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_use_password_credential
    let who: String

    init(_ run: Run_use_password_credential, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private func load_use_password_credential(_ r: Recorder, _ label: String, _ run: Run_use_password_credential, delegate: (any URLSessionDelegate)?,
                     taskDelegate: (any URLSessionTaskDelegate)? = nil, handler: Bool = false,
                     whileAsked: ((URLSessionTask) -> Void)? = nil) {
    run.given = URLCredential(user: run.givenUser, password: "secret", persistence: run.persistence)
    Loader_use_password_credential.current = run
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Loader_use_password_credential.self]
    let session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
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
    if delegate == nil && taskDelegate == nil && !handler {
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

func probe_Foundation_URLSessionChallenges_use_password_credential(_ r: Recorder) {
    let session = Run_use_password_credential()
    load_use_password_credential(r, "session", session, delegate: Both_use_password_credential(session))
    let offered = Run_use_password_credential()
    offered.proposedUser = "offered-user"
    load_use_password_credential(r, "offered", offered, delegate: Both_use_password_credential(offered))
    let permanent = Run_use_password_credential()
    permanent.persistence = .permanent
    load_use_password_credential(r, "permanent", permanent, delegate: Both_use_password_credential(permanent))
    let queueIdle = Run_use_password_credential()
    queueIdle.fromDispatchQueue = true
    load_use_password_credential(r, "queueIdle", queueIdle, delegate: Both_use_password_credential(queueIdle))
    queueIdle.releaseCaller.signal()
    let queueRunsLoop = Run_use_password_credential()
    queueRunsLoop.fromDispatchQueue = true
    queueRunsLoop.runsLoopAfterSend = true
    load_use_password_credential(r, "queueRunsLoop", queueRunsLoop, delegate: Both_use_password_credential(queueRunsLoop))
    queueRunsLoop.releaseCaller.signal()
    let queueNoMethod = Run_use_password_credential()
    queueNoMethod.fromDispatchQueue = true
    load_use_password_credential(r, "queueNoMethod", queueNoMethod, delegate: Plain_use_password_credential(queueNoMethod))
    queueNoMethod.releaseCaller.signal()
}
