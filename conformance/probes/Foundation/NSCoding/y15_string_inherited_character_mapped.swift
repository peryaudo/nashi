// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class Y15MappedStringStorage: NSString, @unchecked Sendable {
    private let units: [unichar] = Array("aé🐈".utf16)

    override var length: Int { units.count }

    override func character(at index: Int) -> unichar {
        units[index]
    }
}

final class Y15MappedString: Y15MappedStringStorage, @unchecked Sendable {}

func probe_Foundation_NSCoding_y15_string_inherited_character_mapped(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("probe.y15.InheritedString", for: Y15MappedString.self)
    archiver.encode(Y15MappedString(), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()

    let propertyList = try? PropertyListSerialization.propertyList(
        from: archiver.encodedData, options: [], format: nil
    )
    let objects = (propertyList as? [String: Any])?["$objects"] as? [Any] ?? []
    let classNames = objects.compactMap { ($0 as? [String: Any])?["$classname"] as? String }
    r.record("archive_classes", classNames.map { name in
        name == NSStringFromClass(Y15MappedString.self) ? "Y15MappedString" : name
    })
    r.record("contains_text", objects.compactMap { $0 as? String }.contains("aé🐈"))
    r.record("write_failed", archiver.error != nil)
}
