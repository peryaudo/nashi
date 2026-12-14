// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CredentialAreaSender_a_challenge_with_response_error: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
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

func probe_Foundation_URLCredential_a_challenge_with_response_error(_ r: Recorder) {
    let space = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let sender = CredentialAreaSender_a_challenge_with_response_error()
    let credential = URLCredential(user: "u", password: "p", persistence: .forSession)
    let url = URL(string: "https://" + space.host + "/login")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: "HTTP/1.1", headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1012)
    let original = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 2, failureResponse: response, error: error, sender: sender)
    do {
        let archive = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("archived", true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: URLAuthenticationChallenge.self, from: archive)
        r.record("decoded", decoded != nil)
        if let value = decoded {
            r.record("failureCount", value.previousFailureCount)
            r.record("proposedUser", value.proposedCredential?.user)
            r.record("responseStatus", (value.failureResponse as? HTTPURLResponse)?.statusCode)
            r.record("responseURL", value.failureResponse?.url?.absoluteString)
            r.record("decodedErrorDomain", (value.error as NSError?)?.domain)
            r.record("decodedErrorCode", (value.error as NSError?)?.code)
            r.record("host", value.protectionSpace.host)
            r.record("hasSender", value.sender != nil)
        }
    } catch {
        let failure = error as NSError
        r.record("errorDomain", failure.domain)
        r.record("errorCode", failure.code)
    }
}
