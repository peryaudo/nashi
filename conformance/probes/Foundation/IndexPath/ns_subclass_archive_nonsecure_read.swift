// SPDX-License-Identifier: Apache-2.0
// Unspecified (U48): reading a subclass archive with an unarchiver that does not require secure coding.
import Foundation
import ProbeKit

final class NonsecureReadPlainSub: NSIndexPath, @unchecked Sendable {}

final class NonsecureReadDecoderSub: NSIndexPath, @unchecked Sendable {
    nonisolated(unsafe) static var coderInits = 0
    override init(indexes: UnsafePointer<Int>?, length: Int) { super.init(indexes: indexes, length: length) }
    required init?(coder: NSCoder) {
        NonsecureReadDecoderSub.coderInits += 1
        super.init(coder: coder)
    }
}

func probe_Foundation_IndexPath_ns_subclass_archive_nonsecure_read(_ r: Recorder) {
    let cases: [(String, NSIndexPath, AnyClass)] = [
        ("plainSub", NonsecureReadPlainSub(indexes: [1, 2], length: 2), NonsecureReadPlainSub.self),
        ("decoderSub", NonsecureReadDecoderSub(indexes: [3, 4, 5], length: 3), NonsecureReadDecoderSub.self),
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
    r.record("coderInits", NonsecureReadDecoderSub.coderInits)
}
