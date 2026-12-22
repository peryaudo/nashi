// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Run_short_sender_answers_using_required_methods: @unchecked Sendable {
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
    var limit = 30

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

private final class Sender_short_sender_answers_using_required_methods: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    let run: Run_short_sender_answers_using_required_methods

    init(_ run: Run_short_sender_answers_using_required_methods) {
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

private final class ShortSender_short_sender_answers_using_required_methods: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    let run: Run_short_sender_answers_using_required_methods

    init(_ run: Run_short_sender_answers_using_required_methods) {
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
}

private final class Loader_short_sender_answers_using_required_methods: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var current: Run_short_sender_answers_using_required_methods?
    private var run: Run_short_sender_answers_using_required_methods?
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
        let sender: any URLAuthenticationChallengeSender = ShortSender_short_sender_answers_using_required_methods(run)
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

private final class Both_short_sender_answers_using_required_methods: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_short_sender_answers_using_required_methods
    let who: String

    init(_ run: Run_short_sender_answers_using_required_methods, _ who: String = "session-delegate") {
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

private func load_short_sender_answers_using_required_methods(_ r: Recorder, _ label: String, _ run: Run_short_sender_answers_using_required_methods, delegate: (any URLSessionDelegate)?,
                     taskDelegate: (any URLSessionTaskDelegate)? = nil, handler: Bool = false,
                     whileAsked: ((URLSessionTask) -> Void)? = nil) {
    run.given = URLCredential(user: run.givenUser, password: "secret", persistence: run.persistence)
    Loader_short_sender_answers_using_required_methods.current = run
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Loader_short_sender_answers_using_required_methods.self]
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

func probe_Foundation_URLSessionChallenges_short_sender_answers_using_required_methods(_ r: Recorder) {
    let useGiven = Run_short_sender_answers_using_required_methods()
    load_short_sender_answers_using_required_methods(r, "useGiven", useGiven, delegate: Both_short_sender_answers_using_required_methods(useGiven))
    let useOffered = Run_short_sender_answers_using_required_methods()
    useOffered.proposedUser = "offered-user"
    load_short_sender_answers_using_required_methods(r, "useOffered", useOffered, delegate: Both_short_sender_answers_using_required_methods(useOffered))
    let defaultOffered = Run_short_sender_answers_using_required_methods()
    defaultOffered.disposition = .performDefaultHandling
    defaultOffered.passCredential = false
    defaultOffered.proposedUser = "offered-user"
    load_short_sender_answers_using_required_methods(r, "defaultOffered", defaultOffered, delegate: Both_short_sender_answers_using_required_methods(defaultOffered))
    let defaultOfferedCredential = Run_short_sender_answers_using_required_methods()
    defaultOfferedCredential.disposition = .performDefaultHandling
    defaultOfferedCredential.proposedUser = "offered-user"
    load_short_sender_answers_using_required_methods(r, "defaultOfferedCredential", defaultOfferedCredential, delegate: Both_short_sender_answers_using_required_methods(defaultOfferedCredential))
    let cancelled = Run_short_sender_answers_using_required_methods()
    cancelled.disposition = .cancelAuthenticationChallenge
    cancelled.passCredential = false
    load_short_sender_answers_using_required_methods(r, "cancelled", cancelled, delegate: Both_short_sender_answers_using_required_methods(cancelled))
    let answeredLate = Run_short_sender_answers_using_required_methods()
    answeredLate.hold = true
    load_short_sender_answers_using_required_methods(r, "answeredLate", answeredLate, delegate: Both_short_sender_answers_using_required_methods(answeredLate)) { task in
        r.record("answeredLate.asked", answeredLate.asked.wait(timeout: .now() + .milliseconds(300)) == .success)
        r.record("answeredLate.senderCallsWhileHeld", answeredLate.senderCount)
        if let handler = answeredLate.held.first {
            DispatchQueue(label: "nashi.challenge.answer").async {
                handler(answeredLate.disposition, answeredLate.given)
                answeredLate.released = true
            }
        }
    }
}
