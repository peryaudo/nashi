// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSString_NSItemProviderWriting(_ r: Recorder) {
    func require<T: NSItemProviderWriting>(_: T.Type) {}
    require(NSString.self)
    r.record("compiled", true)
}
