// SPDX-License-Identifier: Apache-2.0
// Compile probe of ByteCountFormatter through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_ByteCountFormatter_name(_ r: Recorder) {
    r.record("name", String(describing: ByteCountFormatter.self))
}
