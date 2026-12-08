// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): whether bytes is a null pointer for an empty Data converted to NSData.
import Foundation
import ProbeKit

func probe_Foundation_Data_bridge_empty_bytes(_ r: Recorder) {
    let n = Data() as NSData
    r.record("length", n.length)
    r.record("bytesIsNull", UInt(bitPattern: n.bytes) == 0)
}
