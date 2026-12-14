// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class Y15HierarchyError: NSError, @unchecked Sendable {
    override var classForKeyedArchiver: AnyClass? { Y15HierarchyError.self }
}

func probe_Foundation_NSCoding_y15_inherited_secure_error_hierarchy(_ r: Recorder) {
    let object = Y15HierarchyError(domain: "probe.y15.hierarchy", code: 17, userInfo: nil)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(object, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let data = archiver.encodedData

    let className = NSStringFromClass(Y15HierarchyError.self)
    let propertyList = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)
    let objects = (propertyList as? [String: Any])?["$objects"] as? [Any] ?? []
    let classRecord = objects.compactMap { $0 as? [String: Any] }.first {
        ($0["$classname"] as? String) == className
    }
    let hierarchy = classRecord?["$classes"] as? [String]
    r.record("hierarchy", hierarchy?.map { name in
        name.split(separator: ".").last.map(String.init) ?? name
    })

    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    reader.requiresSecureCoding = true
    reader.decodingFailurePolicy = .setErrorAndReturn
    let decoded = reader.decodeObject(of: [Y15HierarchyError.self, NSError.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("decoded", decoded != nil)
    r.record("is_subclass", decoded is Y15HierarchyError)
    r.record("code", (decoded as? NSError)?.code)
    r.record("error_code", (reader.error as NSError?)?.code)
}
