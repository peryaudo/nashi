// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ArchiveSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_a_restore_challenge_plain_response(_ r: Recorder) {
    let space = URLProtectionSpace(host: "slot.example.com", port: 8443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    let url = URL(string: "https://slot.example.com/auth")!
    let response = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 17, textEncodingName: "utf-8")
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 3, failureResponse: response, error: nil, sender: ArchiveSender())
    let archive = try? NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    r.record("archived", archive != nil)
    guard let archive else { return }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLAuthenticationChallenge.self, from: archive)
    r.record("decoded", decoded != nil)
    guard let decoded else { return }
    r.record("host", decoded.protectionSpace.host)
    r.record("failureCount", decoded.previousFailureCount)
    r.record("hasSender", decoded.sender != nil)
    r.record("proposedUser", decoded.proposedCredential?.user)
    r.record("proposedPassword", decoded.proposedCredential?.password)
    r.record("proposedPersistence", decoded.proposedCredential?.persistence.rawValue)
    r.record("responseURL", decoded.failureResponse?.url?.absoluteString)
    r.record("responseMIMEType", decoded.failureResponse?.mimeType)
    r.record("responseEncoding", decoded.failureResponse?.textEncodingName)
    r.record("responseContentLength", decoded.failureResponse?.expectedContentLength)
    r.record("errorDomain", (decoded.error as NSError?)?.domain)
    r.record("errorCode", (decoded.error as NSError?)?.code)
}
