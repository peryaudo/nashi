// SPDX-License-Identifier: Apache-2.0
// Compile probe: share() exists on every publisher and returns Publishers.Share<Self>.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Publisher_share(_ r: Recorder) {
    func call<P: Publisher>(_ publisher: P) -> Publishers.Share<P> {
        return publisher.share()
    }
    let method: (Just<Int>) -> () -> Publishers.Share<Just<Int>> = Just<Int>.share
    _ = method
    r.record("compiles", true)
}
