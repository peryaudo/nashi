// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CredentialAreaSender_h_alternative_sender_replacement: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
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

func probe_Foundation_URLCredential_h_alternative_sender_replacement(_ r: Recorder) {
    let space = URLProtectionSpace(host: "login.example.org", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let sender = CredentialAreaSender_h_alternative_sender_replacement()
    let credential = URLCredential(user: "u", password: "p", persistence: .forSession)
    let url = URL(string: "https://" + space.host + "/login")!
    let response = HTTPURLResponse(url: url, statusCode: 407, httpVersion: "HTTP/1.1", headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1012)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 3, failureResponse: response, error: error, sender: sender)
    let replacement = CredentialAreaSender_h_alternative_sender_replacement()
    let copy = URLAuthenticationChallenge(authenticationChallenge: value, sender: replacement)
    r.record("failureCount", copy.previousFailureCount)
    r.record("proposedUser", copy.proposedCredential?.user)
    r.record("responseStatus", (copy.failureResponse as? HTTPURLResponse)?.statusCode)
    r.record("responseURL", copy.failureResponse?.url?.absoluteString)
    r.record("errorDomain", (copy.error as NSError?)?.domain)
    r.record("errorCode", (copy.error as NSError?)?.code)
    r.record("host", copy.protectionSpace.host)
    r.record("hasSender", copy.sender != nil)
    r.record("hasOriginalSender", copy.sender === sender)
    r.record("sameSpace", copy.protectionSpace === value.protectionSpace)
    r.record("sameCredential", copy.proposedCredential === value.proposedCredential)
    r.record("sameResponse", copy.failureResponse === value.failureResponse)
    r.record("sameError", (copy.error as AnyObject?) === (value.error as AnyObject?))
    r.record("sameSender", copy.sender === replacement)
}
