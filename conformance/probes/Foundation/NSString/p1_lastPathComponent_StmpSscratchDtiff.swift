// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_lastPathComponent_StmpSscratchDtiff(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("lastPathComponent", ns("/tmp/scratch.tiff").lastPathComponent)
}
