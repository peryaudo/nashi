// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CredentialAreaSender_h_nil_fields_negative_count: NSObject, URLAuthenticationChallengeSender, @unchecked Sendable {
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

func probe_Foundation_URLCredential_h_nil_fields_negative_count(_ r: Recorder) {
    let space = URLProtectionSpace(host: "example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)
    let sender = CredentialAreaSender_h_nil_fields_negative_count()
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: -1, failureResponse: nil, error: nil, sender: sender)
    r.record("failureCount", value.previousFailureCount)
    r.record("proposedUser", value.proposedCredential?.user)
    r.record("responseStatus", (value.failureResponse as? HTTPURLResponse)?.statusCode)
    r.record("responseURL", value.failureResponse?.url?.absoluteString)
    r.record("errorDomain", (value.error as NSError?)?.domain)
    r.record("errorCode", (value.error as NSError?)?.code)
    r.record("host", value.protectionSpace.host)
    r.record("hasSender", value.sender != nil)
}
