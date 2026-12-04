// SPDX-License-Identifier: Apache-2.0
// A5: as the public probe a5_xml_readback, with the Int -12 under "q" of an XML archive.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

func probe_Foundation_NSCoding_a5_xml_readback_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(Int(-12), forKey: "q")
    archiver.finishEncoding()
    let unarchiver = reader(archiver.encodedData)
    r.record("opened", unarchiver != nil)
    r.record("q", unarchiver?.decodeInteger(forKey: "q"))
}
