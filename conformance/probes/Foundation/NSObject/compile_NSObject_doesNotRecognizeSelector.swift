// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.doesNotRecognizeSelector(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_doesNotRecognizeSelector(_ r: Recorder) {
    let f: (NSObject) -> (Selector) -> Void = { o in { o.doesNotRecognizeSelector($0) } }
    _ = f
    r.record("compiled", true)
}
