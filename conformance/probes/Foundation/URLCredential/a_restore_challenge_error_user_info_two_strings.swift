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

func probe_Foundation_URLCredential_a_restore_challenge_error_user_info_two_strings(_ r: Recorder) {
    let space = URLProtectionSpace(host: "slot.example.com", port: 8443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    let error = NSError(domain: NSURLErrorDomain, code: -1013, userInfo: ["reason": "retry denied", "detail": "credentials expired"])
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 3, failureResponse: nil, error: error, sender: ArchiveSender())
    let archive = try? NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
    r.record("archived", archive != nil)
    guard let archive else { return }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLAuthenticationChallenge.self, from: archive)
    r.record("decoded", decoded != nil)
    guard let decoded else { return }
    let restoredError = decoded.error as NSError?
    r.record("hasError", restoredError != nil)
    guard let restoredError else { return }
    let encoded = try? JSONSerialization.data(withJSONObject: restoredError.userInfo, options: [.sortedKeys])
    r.record("userInfoJSON", encoded.flatMap { String(data: $0, encoding: .utf8) })
}
