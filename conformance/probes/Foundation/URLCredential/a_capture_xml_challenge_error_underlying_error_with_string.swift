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

func probe_Foundation_URLCredential_a_capture_xml_challenge_error_underlying_error_with_string(_ r: Recorder) {
    let space = URLProtectionSpace(host: "archive.example", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: nil)
    let underlying = NSError(domain: NSURLErrorDomain, code: -1001,
        userInfo: ["reason": "request timed out"])
    let error = NSError(domain: NSURLErrorDomain, code: -1013, userInfo: [NSUnderlyingErrorKey: underlying])
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 2, failureResponse: nil, error: error, sender: ArchiveSender())
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
