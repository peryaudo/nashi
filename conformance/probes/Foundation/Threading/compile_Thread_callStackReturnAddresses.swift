// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_Thread_callStackReturnAddresses(_ r: Recorder) {
    let addresses: [NSNumber] = Thread.callStackReturnAddresses
    _ = addresses
    r.record("compiled", true)
}
