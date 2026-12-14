// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CredentialAreaSender_h_alternative_fields: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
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

func probe_Foundation_URLCredential_h_alternative_fields(_ r: Recorder) {
    let space = URLProtectionSpace(host: "login.example.org", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let sender = CredentialAreaSender_h_alternative_fields()
    let credential = URLCredential(user: "u", password: "p", persistence: .forSession)
    let url = URL(string: "https://" + space.host + "/login")!
    let response = HTTPURLResponse(url: url, statusCode: 407, httpVersion: "HTTP/1.1", headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1012)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 4, failureResponse: response, error: error, sender: sender)
    r.record("failureCount", value.previousFailureCount)
    r.record("proposedUser", value.proposedCredential?.user)
    r.record("responseStatus", (value.failureResponse as? HTTPURLResponse)?.statusCode)
    r.record("responseURL", value.failureResponse?.url?.absoluteString)
    r.record("errorDomain", (value.error as NSError?)?.domain)
    r.record("errorCode", (value.error as NSError?)?.code)
    r.record("host", value.protectionSpace.host)
    r.record("hasSender", value.sender != nil)
}
