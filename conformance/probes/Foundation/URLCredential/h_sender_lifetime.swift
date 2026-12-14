// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class LifetimeSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_h_sender_lifetime(_ r: Recorder) {
    let space = URLProtectionSpace(host: "example.com", port: 443, protocol: NSURLProtectionSpaceHTTPS,
        realm: nil, authenticationMethod: nil)
    var sender: LifetimeSender? = LifetimeSender()
    weak var observer = sender
    let challenge = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 0, failureResponse: nil, error: nil, sender: sender!)
    r.record("initialSenderMatches", challenge.sender === sender)
    sender = nil
    r.record("senderStillAlive", observer != nil)
    r.record("senderStillAvailable", challenge.sender != nil)
    r.record("senderMatchesObserver", observer.map { challenge.sender === $0 })
}
