// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CopyCountingSpace: URLProtectionSpace, @unchecked Sendable {
    private(set) var returnedCopies: [CopyCountingSpace] = []

    override func copy(with zone: NSZone?) -> Any {
        let copy = CopyCountingSpace(host: host, port: port, protocol: self.protocol,
            realm: realm, authenticationMethod: authenticationMethod)
        returnedCopies.append(copy)
        return copy
    }
}

private final class CopyCountingCredential: URLCredential, @unchecked Sendable {
    private(set) var returnedCopies: [CopyCountingCredential] = []

    override func copy(with zone: NSZone?) -> Any {
        let copy = CopyCountingCredential(user: user ?? "", password: password ?? "", persistence: persistence)
        returnedCopies.append(copy)
        return copy
    }
}

private final class CopyCountingResponse: URLResponse, @unchecked Sendable {
    private(set) var returnedCopies: [CopyCountingResponse] = []

    override func copy(with zone: NSZone?) -> Any {
        let copy = CopyCountingResponse(url: url!, mimeType: mimeType, expectedContentLength: 0, textEncodingName: nil)
        returnedCopies.append(copy)
        return copy
    }
}

private final class CopyObserverSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_h_subclass_copy_callbacks(_ r: Recorder) {
    let space = CopyCountingSpace(host: "example.com", port: 443, protocol: NSURLProtectionSpaceHTTPS,
        realm: nil, authenticationMethod: nil)
    let credential = CopyCountingCredential(user: "guest", password: "secret", persistence: .forSession)
    let response = CopyCountingResponse(url: URL(string: "https://example.com")!, mimeType: nil,
        expectedContentLength: 0, textEncodingName: nil)
    func record(_ prefix: String, _ challenge: URLAuthenticationChallenge,
                space: CopyCountingSpace, credential: CopyCountingCredential, response: CopyCountingResponse) {
        let storedSpace = challenge.protectionSpace
        let storedCredential = challenge.proposedCredential
        let storedResponse = challenge.failureResponse
        r.record(prefix + "_spaceCalls", space.returnedCopies.count)
        r.record(prefix + "_credentialCalls", credential.returnedCopies.count)
        r.record(prefix + "_responseCalls", response.returnedCopies.count)
        r.record(prefix + "_originalSpace", storedSpace === space)
        r.record(prefix + "_originalCredential", storedCredential === credential)
        r.record(prefix + "_originalResponse", storedResponse === response)
        r.record(prefix + "_returnedSpace", space.returnedCopies.contains { storedSpace === $0 })
        r.record(prefix + "_returnedCredential", credential.returnedCopies.contains { storedCredential === $0 })
        r.record(prefix + "_returnedResponse", response.returnedCopies.contains { storedResponse === $0 })
    }

    let originalSender = CopyObserverSender()
    let original = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 1, failureResponse: response, error: nil, sender: originalSender)
    record("primary", original, space: space, credential: credential, response: response)
    let sourceSpace = original.protectionSpace
    let sourceCredential = original.proposedCredential
    let sourceResponse = original.failureResponse
    guard let sourceSpace = sourceSpace as? CopyCountingSpace,
          let sourceCredential = sourceCredential as? CopyCountingCredential,
          let sourceResponse = sourceResponse as? CopyCountingResponse else {
        r.record("replacementInputsAreSubclasses", false)
        return
    }
    r.record("replacementInputsAreSubclasses", true)
    let replacementSender = CopyObserverSender()
    let replacement = URLAuthenticationChallenge(authenticationChallenge: original, sender: replacementSender)
    record("replacement", replacement, space: sourceSpace, credential: sourceCredential, response: sourceResponse)
    r.record("replacementSharesSpace", replacement.protectionSpace === sourceSpace)
    r.record("replacementSharesCredential", replacement.proposedCredential === sourceCredential)
    r.record("replacementSharesResponse", replacement.failureResponse === sourceResponse)
}
