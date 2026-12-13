// SPDX-License-Identifier: Apache-2.0
// Unspecified (U40): how the archive of a one-node negative path writes its index.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_archive_negative_singleton(_ r: Recorder) {
    func run(_ label: String, _ index: Int) {
        let original = NSIndexPath(index: index)
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.outputFormat = .xml
        archiver.encode(original, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        let data = archiver.encodedData
        let lines = String(decoding: data, as: UTF8.self).split(separator: "\n").map { String($0.drop(while: { $0.isWhitespace })) }
        let element = lines.firstIndex(of: "<key>NSIndexPathValue</key>").map { lines[$0 + 1] }
        r.record(label + ".element", element)
        let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: data)!
        r.record(label + ".decodedIndex", back.index(atPosition: 0))
    }
    run("minusOne", -1)
    run("min", Int.min)
    run("max", Int.max)
}
