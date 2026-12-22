// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionDelegate {
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        (.performDefaultHandling, nil)
    }
}

func probe_Foundation_URLSessionChallenges_compile_URLSessionDelegate_didReceive_challenge_async(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLSessionDelegate, URLSession, URLAuthenticationChallenge) async -> Void = { delegate, session, challenge in
            _ = await delegate.urlSession?(session, didReceive: challenge)
        }
    }
    _ = checkDeclaration
    let _: any URLSessionDelegate = Delegate()
    r.record("compiled", true)
}
