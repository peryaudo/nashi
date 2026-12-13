// SPDX-License-Identifier: Apache-2.0
// decoding of a top-level and a function-local subclass archive, with errors.
import Foundation
import ProbeKit

final class TopIPSub: NSIndexPath, @unchecked Sendable {}

func probe_Foundation_IndexPath_ns_subclass_archive_decode_scope(_ r: Recorder) {
    final class LocalIPSub: NSIndexPath, @unchecked Sendable {}
    func names(_ data: Data) -> [String] {
        let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        var out: [String] = []
        for x in (plist?["$objects"] as? [Any]) ?? [] { if let d = x as? [String: Any], let n = d["$classname"] as? String { out.append(n) } }
        return out
    }
    func run(_ label: String, _ o: NSIndexPath, _ own: AnyClass) {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: false)
        let runtimeName = NSStringFromClass(own)
        r.record(label + ".archivedNameMatchesRuntime", names(data).contains(runtimeName))
        r.record(label + ".archivedNameCount", names(data).count)
        do {
            let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSIndexPath.self, own], from: data)
            r.record(label + ".decoded", back != nil)
            r.record(label + ".sameClass", back.map { type(of: $0) == own })
            r.record(label + ".indexes", (back as? NSIndexPath).map { Array($0 as IndexPath) })
        } catch {
            let e = error as NSError
            r.record(label + ".decoded", false)
            r.record(label + ".errorDomain", e.domain)
            r.record(label + ".errorCode", e.code)
        }
        do {
            let back = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSIndexPath.self, from: data)
            r.record(label + ".baseOnlyDecoded", back != nil)
        } catch {
            let e = error as NSError
            r.record(label + ".baseOnlyDecoded", false)
            r.record(label + ".baseOnlyErrorCode", e.code)
        }
    }
    run("plain", NSIndexPath(indexes: [1, 2], length: 2), NSIndexPath.self)
    run("top", TopIPSub(indexes: [1, 2], length: 2), TopIPSub.self)
    run("local", LocalIPSub(indexes: [1, 2], length: 2), LocalIPSub.self)
}
