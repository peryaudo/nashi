// SPDX-License-Identifier: Apache-2.0
// A5: the first eight bytes, as text, of the binary archive of A4.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a5_binary_prefix(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    archiver.finishEncoding()
    let data = archiver.encodedData

    r.record("prefix", String(decoding: data.prefix(8), as: UTF8.self))
}
