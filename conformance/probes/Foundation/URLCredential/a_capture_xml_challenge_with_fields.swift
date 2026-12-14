// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ArchiveCaptureSender_with_fields: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_a_capture_xml_challenge_with_fields(_ r: Recorder) {
    let space = URLProtectionSpace(host: "archive.example.com", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: "members", authenticationMethod: nil)
    let sender = ArchiveCaptureSender_with_fields()
    let credential = URLCredential(user: "archive-user", password: "fixture-password", persistence: .forSession)
    let url = URL(string: "https://archive.example.com/login")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: nil, headerFields: nil)!
    let error = NSError(domain: NSURLErrorDomain, code: -1012)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 2, failureResponse: response, error: error, sender: sender)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(value, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    r.record("archiveXML", String(data: archiver.encodedData, encoding: .utf8))
}
