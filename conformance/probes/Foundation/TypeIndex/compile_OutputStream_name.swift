// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_OutputStream_name(_ r: Recorder) {
    r.record("name", String(describing: OutputStream.self))
}
