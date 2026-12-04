// SPDX-License-Identifier: Apache-2.0
// A5: an unarchiver reads n back as 7 from the XML archive of A4.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_a5_xml_readback(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.outputFormat = .xml
    archiver.encode(Int(7), forKey: "n")
    archiver.encode(NSString(string: "s"), forKey: "o")
    archiver.finishEncoding()
    let unarchiver = reader(archiver.encodedData)
    r.record("opened", unarchiver != nil)
    r.record("n", unarchiver?.decodeInteger(forKey: "n"))
}
