// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class Y15HierarchyBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    let value: Int

    init(value: Int) {
        self.value = value
        super.init()
    }

    required init?(coder: NSCoder) {
        value = coder.decodeInteger(forKey: "value")
        super.init()
    }

    func encode(with coder: NSCoder) {
        coder.encode(value, forKey: "value")
    }
}

final class Y15HierarchyObject: Y15HierarchyBase {}

func probe_Foundation_NSCoding_y15_inherited_secure_object_hierarchy(_ r: Recorder) {
    let object = Y15HierarchyObject(value: 23)
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(object, forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let data = archiver.encodedData

    let className = NSStringFromClass(Y15HierarchyObject.self)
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
    let decoded = reader.decodeObject(of: [Y15HierarchyObject.self, Y15HierarchyBase.self], forKey: NSKeyedArchiveRootObjectKey)
    r.record("decoded", decoded != nil)
    r.record("is_subclass", decoded is Y15HierarchyObject)
    r.record("value", (decoded as? Y15HierarchyBase)?.value)
    r.record("error_code", (reader.error as NSError?)?.code)
}
