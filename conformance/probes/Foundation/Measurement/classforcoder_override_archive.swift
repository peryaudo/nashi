// SPDX-License-Identifier: Apache-2.0
// An override of classForCoder, inherited by a further subclass: the keyed archiver's class and
// the class of the object read back from a non-secure archive.
import Foundation
import ProbeKit

class MeasurementSubstituteBase: NSObject, NSCoding {
    var count = 0
    override init() { super.init() }
    required init?(coder: NSCoder) {
        super.init()
        count = coder.decodeInteger(forKey: "count")
    }
    func encode(with coder: NSCoder) { coder.encode(count, forKey: "count") }
}

class MeasurementSubstituteChild: MeasurementSubstituteBase {
    override var classForCoder: AnyClass { MeasurementSubstituteBase.self }
}

final class MeasurementSubstituteGrandchild: MeasurementSubstituteChild {}

func probe_Foundation_Measurement_classforcoder_override_archive(_ r: Recorder) {
    let cases: [(String, MeasurementSubstituteBase)] = [
        ("child", MeasurementSubstituteChild()),
        ("grandchild", MeasurementSubstituteGrandchild()),
    ]
    for (name, object) in cases {
        object.count = 7
        let archiverClass: AnyClass? = object.classForKeyedArchiver
        r.record("\(name).archiverClassIsBase", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementSubstituteBase.self) } ?? false)
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false)
            let reader = try NSKeyedUnarchiver(forReadingFrom: data)
            reader.requiresSecureCoding = false
            let read = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? MeasurementSubstituteBase
            reader.finishDecoding()
            r.record("\(name).readClassIsBase", read.map { ObjectIdentifier(type(of: $0)) == ObjectIdentifier(MeasurementSubstituteBase.self) } ?? false)
            r.record("\(name).readCount", read?.count)
        } catch {
            let ns = error as NSError
            r.record("\(name).error", ["domain": ns.domain, "code": ns.code] as [String: Any])
        }
    }
}
