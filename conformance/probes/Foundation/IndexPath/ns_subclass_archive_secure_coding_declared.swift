// SPDX-License-Identifier: Apache-2.0
// Unspecified (U38): secure archive of a subclass that overrides supportsSecureCoding and init(coder:).
import Foundation
import ProbeKit

final class SecDeclaredSub: NSIndexPath, @unchecked Sendable {
    nonisolated(unsafe) static var coderInits = 0
    override class var supportsSecureCoding: Bool { true }
    override init(indexes: UnsafePointer<Int>?, length: Int) { super.init(indexes: indexes, length: length) }
    required init?(coder: NSCoder) {
        SecDeclaredSub.coderInits += 1
        super.init(coder: coder)
    }
}

func probe_Foundation_IndexPath_ns_subclass_archive_secure_coding_declared(_ r: Recorder) {
    do {
        let o = SecDeclaredSub(indexes: [1, 2], length: 2)
        let data = try NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
        r.record("archived", true)
        for (label, classes) in [("both", [NSIndexPath.self, SecDeclaredSub.self]), ("ownOnly", [SecDeclaredSub.self])] as [(String, [AnyClass])] {
            do {
                let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
                r.record(label + ".decoded", back != nil)
                r.record(label + ".sameClass", back.map { type(of: $0) == SecDeclaredSub.self })
                r.record(label + ".indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
            } catch {
                r.record(label + ".decoded", false)
                r.record(label + ".errorCode", (error as NSError).code)
            }
        }
    } catch {
        r.record("archived", false)
        r.record("archiveErrorCode", (error as NSError).code)
    }
    r.record("coderInits", SecDeclaredSub.coderInits)
}
