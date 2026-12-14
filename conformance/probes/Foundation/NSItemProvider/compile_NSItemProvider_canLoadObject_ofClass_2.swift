// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_canLoadObject_ofClass_2(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: (String.Type) -> Bool = p.canLoadObject
    }
    _ = check
    r.record("compiled", true)
}
