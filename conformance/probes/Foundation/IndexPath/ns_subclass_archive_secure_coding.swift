// SPDX-License-Identifier: Apache-2.0
// secure-coding archive and decode of a plain subclass and of one that overrides init(coder:).
import Foundation
import ProbeKit

final class SecPlainSub: NSIndexPath, @unchecked Sendable {}

final class SecOverrideSub: NSIndexPath, @unchecked Sendable {
    nonisolated(unsafe) static var coderInits = 0
    override init(indexes: UnsafePointer<Int>?, length: Int) { super.init(indexes: indexes, length: length) }
    required init?(coder: NSCoder) {
        SecOverrideSub.coderInits += 1
        super.init(coder: coder)
    }
}

func probe_Foundation_IndexPath_ns_subclass_archive_secure_coding(_ r: Recorder) {
    func run(_ label: String, _ o: NSIndexPath, _ own: AnyClass) {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true)
            r.record(label + ".archived", true)
            for (n, classes) in [("both", [NSIndexPath.self, own]), ("baseOnly", [NSIndexPath.self]), ("ownOnly", [own])] as [(String, [AnyClass])] {
                do {
                    let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
                    r.record(label + "." + n + ".decoded", back != nil)
                    r.record(label + "." + n + ".sameClass", back.map { type(of: $0) == own })
                    r.record(label + "." + n + ".indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
                } catch {
                    let e = error as NSError
                    r.record(label + "." + n + ".decoded", false)
                    r.record(label + "." + n + ".errorCode", e.code)
                }
            }
        } catch {
            r.record(label + ".archived", false)
            r.record(label + ".archiveErrorCode", (error as NSError).code)
        }
    }
    run("plainSub", SecPlainSub(indexes: [1, 2], length: 2), SecPlainSub.self)
    run("overrideSub", SecOverrideSub(indexes: [1, 2], length: 2), SecOverrideSub.self)
    r.record("overrideCoderInits", SecOverrideSub.coderInits)
}
