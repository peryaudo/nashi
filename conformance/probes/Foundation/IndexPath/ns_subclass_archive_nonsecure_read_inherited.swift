// SPDX-License-Identifier: Apache-2.0
// Unspecified (U48): nonsecure reading of a leaf under an intermediate supportsSecureCoding override.
import Foundation
import ProbeKit

class NonsecureReadIntermediate: NSIndexPath, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}
final class NonsecureReadLeaf: NonsecureReadIntermediate, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_subclass_archive_nonsecure_read_inherited(_ r: Recorder) {
    let cases: [(String, NSIndexPath, AnyClass)] = [
        ("leaf", NonsecureReadLeaf(indexes: [6, 7], length: 2), NonsecureReadLeaf.self),
        ("intermediate", NonsecureReadIntermediate(indexes: [6, 7], length: 2), NonsecureReadIntermediate.self),
    ]
    for (label, object, own) in cases {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false)
            let reader = try NSKeyedUnarchiver(forReadingFrom: data)
            reader.requiresSecureCoding = false
            reader.decodingFailurePolicy = .setErrorAndReturn
            let back = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
            r.record(label + ".decoded", back != nil)
            r.record(label + ".sameClass", back.map { type(of: $0 as AnyObject) == own })
            r.record(label + ".indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
            r.record(label + ".errorCode", reader.error.map { ($0 as NSError).code })
            reader.finishDecoding()
        } catch {
            r.record(label + ".thrownCode", (error as NSError).code)
        }
    }
}
