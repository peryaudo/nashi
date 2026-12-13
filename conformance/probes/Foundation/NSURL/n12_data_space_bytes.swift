// SPDX-License-Identifier: Apache-2.0
// N12: bytes with a raw space and a Latin-1 byte.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n12_data_space_bytes(_ r: Recorder) {
    let n = NSURL(dataRepresentation: Data([0x61, 0x20, 0x62, 0xE9]), relativeTo: nil)
    let absolute: String? = n.absoluteString
    r.record("relativeString", n.relativeString)
    r.record("absoluteString", absolute)
    r.record("data", [UInt8](n.dataRepresentation).map { Int($0) })
}
