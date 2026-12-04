// SPDX-License-Identifier: Apache-2.0
// K1: NSCoder() builds and makes an instance of NSCoder.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k1_nscoder_init(_ r: Recorder) {
    let coder = NSCoder()
    r.record("is_nscoder", coder.isKind(of: NSCoder.self))
    r.record("is_keyed_archiver", coder.isKind(of: NSKeyedArchiver.self))
}
