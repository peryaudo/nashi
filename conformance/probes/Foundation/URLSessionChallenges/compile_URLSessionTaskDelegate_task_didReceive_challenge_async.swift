// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Delegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        (.performDefaultHandling, nil)
    }
}

func probe_Foundation_URLSessionChallenges_compile_URLSessionTaskDelegate_task_didReceive_challenge_async(_ r: Recorder) {
    func checkDeclaration() {
        let _: (any URLSessionTaskDelegate, URLSession, URLSessionTask, URLAuthenticationChallenge) async -> Void = { delegate, session, task, challenge in
            _ = await delegate.urlSession?(session, task: task, didReceive: challenge)
        }
    }
    _ = checkDeclaration
    let _: any URLSessionTaskDelegate = Delegate()
    r.record("compiled", true)
}
