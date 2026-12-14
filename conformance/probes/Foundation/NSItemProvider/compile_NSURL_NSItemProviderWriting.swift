// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSURL_NSItemProviderWriting(_ r: Recorder) {
    func require<T: NSItemProviderWriting>(_: T.Type) {}
    require(NSURL.self)
    r.record("compiled", true)
}
