// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSString_NSItemProviderReading(_ r: Recorder) {
    func require<T: NSItemProviderReading>(_: T.Type) {}
    require(NSString.self)
    r.record("compiled", true)
}
