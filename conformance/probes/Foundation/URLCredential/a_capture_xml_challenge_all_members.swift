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

func probe_Foundation_URLCredential_a_capture_xml_challenge_all_members(_ r: Recorder) {
    let space = URLProtectionSpace(host: "slot.example.com", port: 8443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: NSURLAuthenticationMethodHTTPDigest)
    let credential = URLCredential(user: "member", password: "secret", persistence: .permanent)
    let url = URL(string: "https://slot.example.com/auth")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: "HTTP/1.1", headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1013)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 3, failureResponse: response, error: error, sender: ArchiveSender())
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
