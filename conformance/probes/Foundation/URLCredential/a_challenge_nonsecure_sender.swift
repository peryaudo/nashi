// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CredentialAreaSender_a_challenge_nonsecure_sender: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
    private(set) var calls: [String] = []

    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {
        calls.append("use")
    }

    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {
        calls.append("continue")
    }

    func cancel(_ challenge: URLAuthenticationChallenge) {
        calls.append("cancel")
    }

    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {
        calls.append("default")
    }

    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {
        calls.append("reject")
    }
}

func probe_Foundation_URLCredential_a_challenge_nonsecure_sender(_ r: Recorder) {
    let space = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let sender = CredentialAreaSender_a_challenge_nonsecure_sender()
    let credential = URLCredential(user: "u", password: "p", persistence: .forSession)
    let original = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 2, failureResponse: nil, error: nil, sender: sender)
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        r.record("archived", true)
        let decoded = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(archive)
        r.record("decodedChallenge", decoded is URLAuthenticationChallenge)
    } catch {
        let failure = error as NSError
        r.record("errorDomain", failure.domain)
        r.record("errorCode", failure.code)
    }
}
