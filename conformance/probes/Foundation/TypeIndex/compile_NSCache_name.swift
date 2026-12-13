// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCache through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSCache_name(_ r: Recorder) {
    r.record("name", String(describing: NSCache<NSString, NSString>.self))
}
