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

func probe_Foundation_URLCredential_a_restore_challenge_error_underlying_error_with_string(_ r: Recorder) {
    let space = URLProtectionSpace(host: "archive.example", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: nil)
    let underlying = NSError(domain: NSURLErrorDomain, code: -1001,
        userInfo: ["reason": "request timed out"])
    let error = NSError(domain: NSURLErrorDomain, code: -1013, userInfo: [NSUnderlyingErrorKey: underlying])
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 2, failureResponse: nil, error: error, sender: ArchiveSender())
    let archive = try? NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    r.record("archived", archive != nil)
    guard let archive else { return }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLAuthenticationChallenge.self, from: archive)
    r.record("decoded", decoded != nil)
    let nested = (decoded?.error as NSError?)?.userInfo[NSUnderlyingErrorKey] as? NSError
    r.record("hasUnderlyingError", nested != nil)
    guard let nested else { return }
    r.record("domain", nested.domain)
    r.record("code", nested.code)
    let userInfo = try? JSONSerialization.data(withJSONObject: nested.userInfo, options: [.sortedKeys])
    r.record("userInfoJSON", userInfo.flatMap { String(data: $0, encoding: .utf8) })
}
