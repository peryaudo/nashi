// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p1_pathExtension_examples(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("values", ["/tmp/scratch.tiff", ".scratch.tiff", "/tmp/scratch", "/tmp/", "/tmp/scratch..tiff"].map { ns($0).pathExtension })
}
