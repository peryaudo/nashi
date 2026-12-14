// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSMutableString_NSItemProviderReading(_ r: Recorder) {
    func require<T: NSItemProviderReading>(_: T.Type) {}
    require(NSMutableString.self)
    r.record("compiled", true)
}
