// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_NSObjectProtocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_: T.Type) {}
    require(NSItemProvider.self)
    r.record("compiled", true)
}
