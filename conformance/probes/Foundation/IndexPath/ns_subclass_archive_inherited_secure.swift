// SPDX-License-Identifier: Apache-2.0
// Unspecified (U47): archiving a subclass that inherits a supportsSecureCoding override from an intermediate subclass.
import Foundation
import ProbeKit

class SecIntermediate: NSIndexPath, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}
final class SecLeaf: SecIntermediate, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_subclass_archive_inherited_secure(_ r: Recorder) {
    let object = SecLeaf(indexes: [1, 2], length: 2)
    for (mode, secure) in [("secure", true), ("nonsecure", false)] {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: secure)
            r.record(mode + ".archived", true)
            let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
            let objects = (plist?["$objects"] as? [Any]) ?? []
            let chains = objects.compactMap { ($0 as? [String: Any])?["$classes"] as? [String] }
            r.record(mode + ".classes", chains.map { $0.map { String($0.split(separator: ".").last ?? "") } })
            for (label, classes) in [("both", [NSIndexPath.self, SecLeaf.self]), ("ownOnly", [SecLeaf.self])] as [(String, [AnyClass])] {
                let key = mode + "." + label
                do {
                    let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data)
                    r.record(key + ".decoded", back != nil)
                    r.record(key + ".sameClass", back.map { type(of: $0) == SecLeaf.self })
                    r.record(key + ".indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
                } catch {
                    r.record(key + ".decoded", false)
                    r.record(key + ".errorCode", (error as NSError).code)
                }
            }
        } catch {
            r.record(mode + ".archived", false)
            r.record(mode + ".errorCode", (error as NSError).code)
        }
    }
}
