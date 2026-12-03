// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a17_lastPathComponent_cSSSd_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lastPathComponent", ns("c///d").lastPathComponent)
}
