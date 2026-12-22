// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDelegate {
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        (.performDefaultHandling, nil)
    }
}

func probe_Foundation_URLSessionChallenges_compile_URLSessionDelegate_didReceive_challenge_async(_ r: Recorder) {
    // The method is exposed to Objective-C only because it matches the protocol's optional requirement.
    let _: Selector = #selector(Delegate.urlSession(_:didReceive:))
    let _: any URLSessionDelegate = Delegate()
    r.record("compiled", true)
}
