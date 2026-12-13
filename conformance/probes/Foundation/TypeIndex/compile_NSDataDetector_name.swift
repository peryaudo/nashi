// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDataDetector through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSDataDetector_name(_ r: Recorder) {
    r.record("name", String(describing: NSDataDetector.self))
}
