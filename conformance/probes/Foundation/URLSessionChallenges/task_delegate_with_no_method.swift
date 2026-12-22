// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Run_task_delegate_with_no_method: @unchecked Sendable {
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
    var limit = 20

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

private final class Sender_task_delegate_with_no_method: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    let run: Run_task_delegate_with_no_method

    init(_ run: Run_task_delegate_with_no_method) {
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

private final class Loader_task_delegate_with_no_method: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var current: Run_task_delegate_with_no_method?
    private var run: Run_task_delegate_with_no_method?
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
        let sender: any URLAuthenticationChallengeSender = Sender_task_delegate_with_no_method(run)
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

private final class Both_task_delegate_with_no_method: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_task_delegate_with_no_method
    let who: String

    init(_ run: Run_task_delegate_with_no_method, _ who: String = "session-delegate") {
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

private final class SessionOnly_task_delegate_with_no_method: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_task_delegate_with_no_method
    let who: String

    init(_ run: Run_task_delegate_with_no_method, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
    }

    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                    completionHandler: @escaping @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        run.received.append(challenge)
        run.noteDelegate(who + " sessionMethod onDelegateQueue=" + String(OperationQueue.current === session.delegateQueue))
        run.answer(completionHandler)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        run.addBytes(data.count)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        run.complete(error)
    }
}

private final class TaskOnly_task_delegate_with_no_method: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_task_delegate_with_no_method
    let who: String

    init(_ run: Run_task_delegate_with_no_method, _ who: String = "session-delegate") {
        self.run = run
        self.who = who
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

private final class Plain_task_delegate_with_no_method: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let run: Run_task_delegate_with_no_method
    let who: String

    init(_ run: Run_task_delegate_with_no_method, _ who: String = "session-delegate") {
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

private func load_task_delegate_with_no_method(_ r: Recorder, _ label: String, _ run: Run_task_delegate_with_no_method, delegate: (any URLSessionDelegate)?,
                     taskDelegate: (any URLSessionTaskDelegate)? = nil, handler: Bool = false,
                     whileAsked: ((URLSessionTask) -> Void)? = nil) {
    run.given = URLCredential(user: run.givenUser, password: "secret", persistence: run.persistence)
    Loader_task_delegate_with_no_method.current = run
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Loader_task_delegate_with_no_method.self]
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

func probe_Foundation_URLSessionChallenges_task_delegate_with_no_method(_ r: Recorder) {
    let bothBasic = Run_task_delegate_with_no_method()
    load_task_delegate_with_no_method(r, "bothBasic", bothBasic, delegate: Both_task_delegate_with_no_method(bothBasic), taskDelegate: Plain_task_delegate_with_no_method(bothBasic, "task-delegate"))
    let bothNtlm = Run_task_delegate_with_no_method()
    bothNtlm.method = NSURLAuthenticationMethodNTLM
    load_task_delegate_with_no_method(r, "bothNtlm", bothNtlm, delegate: Both_task_delegate_with_no_method(bothNtlm), taskDelegate: Plain_task_delegate_with_no_method(bothNtlm, "task-delegate"))
    let sessionOnlyBasic = Run_task_delegate_with_no_method()
    load_task_delegate_with_no_method(r, "sessionOnlyBasic", sessionOnlyBasic, delegate: SessionOnly_task_delegate_with_no_method(sessionOnlyBasic), taskDelegate: Plain_task_delegate_with_no_method(sessionOnlyBasic, "task-delegate"))
    let sessionOnlyNtlm = Run_task_delegate_with_no_method()
    sessionOnlyNtlm.method = NSURLAuthenticationMethodNTLM
    load_task_delegate_with_no_method(r, "sessionOnlyNtlm", sessionOnlyNtlm, delegate: SessionOnly_task_delegate_with_no_method(sessionOnlyNtlm), taskDelegate: Plain_task_delegate_with_no_method(sessionOnlyNtlm, "task-delegate"))
    let taskOnlyBasic = Run_task_delegate_with_no_method()
    load_task_delegate_with_no_method(r, "taskOnlyBasic", taskOnlyBasic, delegate: TaskOnly_task_delegate_with_no_method(taskOnlyBasic), taskDelegate: Plain_task_delegate_with_no_method(taskOnlyBasic, "task-delegate"))
    let taskOnlyNtlm = Run_task_delegate_with_no_method()
    taskOnlyNtlm.method = NSURLAuthenticationMethodNTLM
    load_task_delegate_with_no_method(r, "taskOnlyNtlm", taskOnlyNtlm, delegate: TaskOnly_task_delegate_with_no_method(taskOnlyNtlm), taskDelegate: Plain_task_delegate_with_no_method(taskOnlyNtlm, "task-delegate"))
}
