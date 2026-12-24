// SPDX-License-Identifier: Apache-2.0
// How a protocol's authentication challenge reaches the delegates and its sender
// (docs/spec/Foundation/URLSessionChallenges.md).

import ObjectiveC
import FoundationEssentials
import Dispatch
internal import NashiRuntime

/// The thread a session starts and stops its protocols on. It runs a run loop, so a protocol can
/// schedule on it and can be answered on it.
internal final class ProtocolThread: @unchecked Sendable {
    private final class Started: @unchecked Sendable {
        var loop: RunLoop?
        let ready = DispatchSemaphore(value: 0)
    }

    private let loop: RunLoop
    private let port = Port()

    init() {
        let started = Started()
        let port = port
        Thread {
            let loop = RunLoop.current
            loop.add(port, forMode: .default)
            started.loop = loop
            started.ready.signal()
            while loop.run(mode: .default, before: .distantFuture) {}
        }.start()
        started.ready.wait()
        loop = started.loop!
    }

    deinit {
        let loop = UncheckedBox(loop)
        let port = UncheckedBox(port)
        self.loop.perform { loop.value.remove(port.value, forMode: .default) }
    }

    /// Runs `body` on the thread once it is free.
    func perform(_ body: @escaping @Sendable () -> Void) {
        loop.perform(body)
    }

    /// Runs `body` on the thread and returns when it has run.
    func sync(_ body: @escaping () -> Void) {
        let done = DispatchSemaphore(value: 0)
        let body = UncheckedBox(body)
        loop.perform {
            body.value()
            done.signal()
        }
        done.wait()
    }
}

private struct UncheckedBox<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}

/// Answers a challenge's sender on the protocol's loading thread, whichever thread sent the
/// challenge (memo, U18).
internal struct ChallengeReply: Sendable {
    let thread: ProtocolThread

    /// What the sender is told when no delegate decides (memo, U8).
    func answerByDefault(_ challenge: URLAuthenticationChallenge) {
        if let proposed = challenge.proposedCredential {
            use(proposed, for: challenge)
        } else {
            performDefaultHandling(challenge)
        }
    }

    /// A delegate's answer, other than cancellation, which is the task's.
    func answer(_ challenge: URLAuthenticationChallenge, disposition: URLSession.AuthChallengeDisposition,
                credential: URLCredential?) {
        switch disposition {
        case .useCredential:
            if let credential {
                use(credential, for: challenge)
            } else {
                performDefaultHandling(challenge)
            }
        case .performDefaultHandling:
            answerByDefault(challenge)
        case .rejectProtectionSpace:
            performDefaultHandling(challenge)
        default:
            // Raw values outside the cases call nothing (memo, U7).
            break
        }
    }

    private func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {
        let credential = credential.instanceCopy()
        tell(about: challenge) { $0.use(credential, for: challenge) }
    }

    private func performDefaultHandling(_ challenge: URLAuthenticationChallenge) {
        tell(about: challenge) { sender in
            guard let perform = sender.performDefaultHandling else {
                preconditionFailure("The challenge's sender has to implement performDefaultHandling(for:)")
            }
            perform(challenge)
        }
    }

    /// The sender of a challenge with a failure response is told nothing (memo, U2).
    private func tell(about challenge: URLAuthenticationChallenge,
                      _ call: @escaping @Sendable (any URLAuthenticationChallengeSender) -> Void) {
        guard challenge.failureResponse == nil else { return }
        thread.perform {
            if let sender = challenge.sender { call(sender) }
        }
    }
}

/// The delegate method that is asked about a challenge.
internal struct ChallengeDelegate {
    typealias Answer = @Sendable (URLSession.AuthChallengeDisposition, URLCredential?) -> Void

    let ask: @Sendable (URLSession, URLAuthenticationChallenge, @escaping Answer) -> Void

    /// The session method comes first for a session-level challenge, the task's delegate before
    /// the session's (memo, U10).
    init?(for space: URLProtectionSpace, task: URLSessionTask, session: (any URLSessionDelegate)?) {
        let sessionLevel = [NSURLAuthenticationMethodNTLM, NSURLAuthenticationMethodNegotiate,
                            NSURLAuthenticationMethodClientCertificate, NSURLAuthenticationMethodServerTrust]
            .contains(space.authenticationMethod)
        let own = task.delegate
        let chosen = (sessionLevel ? Self.sessionMethod(own) ?? Self.sessionMethod(session) : nil)
            ?? Self.taskMethod(own, for: task) ?? Self.taskMethod(session as? any URLSessionTaskDelegate, for: task)
        guard let chosen else { return nil }
        ask = chosen
    }

    private typealias Ask = @Sendable (URLSession, URLAuthenticationChallenge, @escaping Answer) -> Void

    private static func sessionMethod(_ delegate: (any URLSessionDelegate)?) -> Ask? {
        guard let delegate else { return nil }
        if delegate.urlSession(_:didReceive:completionHandler:) != nil {
            return { delegate.urlSession?($0, didReceive: $1, completionHandler: $2) }
        }
        guard delegate.responds(to: #selector(AsyncChallengeReceiver.sessionChallenge(_:didReceive:completionHandler:))) else { return nil }
        let receiver = unsafeBitCast(delegate, to: (any AsyncChallengeReceiver).self)
        return { receiver.sessionChallenge?($0, didReceive: $1, completionHandler: $2) }
    }

    private static func taskMethod(_ delegate: (any URLSessionTaskDelegate)?, for task: URLSessionTask) -> Ask? {
        guard let delegate else { return nil }
        if delegate.urlSession(_:task:didReceive:completionHandler:) != nil {
            return { delegate.urlSession?($0, task: task, didReceive: $1, completionHandler: $2) }
        }
        guard delegate.responds(to: #selector(AsyncChallengeReceiver.taskChallenge(_:task:didReceive:completionHandler:))) else { return nil }
        let receiver = unsafeBitCast(delegate, to: (any AsyncChallengeReceiver).self)
        return { receiver.taskChallenge?($0, task: task, didReceive: $1, completionHandler: $2) }
    }
}

/// The `async` requirements as Objective-C sees them, under the selectors the compiler infers for
/// them (memo, Declarations). Swift cannot call an optional `async` requirement: the pinned
/// compiler asserts while lowering the call.
@objc private protocol AsyncChallengeReceiver: Sendable {
    @objc(urlSession:didReceive:completionHandler:)
    optional func sessionChallenge(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge,
                                   completionHandler: @escaping ChallengeDelegate.Answer)

    @objc(urlSession:task:didReceive:completionHandler:)
    optional func taskChallenge(_ session: URLSession, task: URLSessionTask,
                                didReceive challenge: URLAuthenticationChallenge,
                                completionHandler: @escaping ChallengeDelegate.Answer)
}

/// The sender of the challenge a delegate is given. A delegate answers through its handler, and
/// the sender is for information only (memo D7).
internal final class SessionChallengeSender: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {
        nashiUnimplemented("URLAuthenticationChallengeSender.use(_:for:)")
    }

    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {
        nashiUnimplemented("URLAuthenticationChallengeSender.continueWithoutCredential(for:)")
    }

    func cancel(_ challenge: URLAuthenticationChallenge) {
        nashiUnimplemented("URLAuthenticationChallengeSender.cancel(_:)")
    }

    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {
        nashiUnimplemented("URLAuthenticationChallengeSender.performDefaultHandling(for:)")
    }

    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {
        nashiUnimplemented("URLAuthenticationChallengeSender.rejectProtectionSpaceAndContinue(with:)")
    }
}

extension URLAuthenticationChallenge {
    /// The challenge a delegate is given: equal parts in other objects, and a sender of the
    /// session's own (memo, U2).
    internal func delegateCopy() -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(protectionSpace: protectionSpace.instanceCopy(),
                                   proposedCredential: proposedCredential?.instanceCopy(),
                                   previousFailureCount: previousFailureCount,
                                   failureResponse: failureResponse?.sessionCopy(), error: error,
                                   sender: SessionChallengeSender())
    }
}
