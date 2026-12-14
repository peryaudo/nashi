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

func probe_Foundation_URLCredential_a_restore_challenge_all_members(_ r: Recorder) {
    let space = URLProtectionSpace(host: "slot.example.com", port: 8443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    let credential = URLCredential(user: "member", password: "secret", persistence: .permanent)
    let url = URL(string: "https://slot.example.com/auth")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: "HTTP/1.1", headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1013)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 3, failureResponse: response, error: error, sender: ArchiveSender())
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
    r.record("responseStatus", (decoded.failureResponse as? HTTPURLResponse)?.statusCode)
    r.record("responseURL", decoded.failureResponse?.url?.absoluteString)
    r.record("errorDomain", (decoded.error as NSError?)?.domain)
    r.record("errorCode", (decoded.error as NSError?)?.code)
}
