// SPDX-License-Identifier: Apache-2.0
// W2: a body of withLock(_:) on an NSLock that throws an error of the probe's own: the call throws
// that error, and the lock was given up (try() true).
import Foundation
import ProbeKit

func probe_Foundation_Threading_w2_withlock_throws(_ r: Recorder) {
    struct ProbeError: Error { let code: Int }
    let lock = NSLock()
    var caught: Int? = nil
    do {
        try lock.withLock { () throws -> Void in throw ProbeError(code: 7) }
    } catch let error as ProbeError {
        caught = error.code
    } catch {
        caught = -1
    }
    let after = lock.try()
    if after { lock.unlock() }
    r.record("caught", caught)
    r.record("try_after", after)
}
