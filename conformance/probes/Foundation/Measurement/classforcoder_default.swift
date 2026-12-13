// SPDX-License-Identifier: Apache-2.0
// The class classForCoder and classForKeyedArchiver give for objects that override neither.
import Foundation
import ProbeKit

class MeasurementDefaultCoderParent: NSObject {}
final class MeasurementDefaultCoderChild: MeasurementDefaultCoderParent {}

func probe_Foundation_Measurement_classforcoder_default(_ r: Recorder) {
    let cases: [(String, NSObject, AnyClass)] = [
        ("root", NSObject(), NSObject.self),
        ("parent", MeasurementDefaultCoderParent(), MeasurementDefaultCoderParent.self),
        ("child", MeasurementDefaultCoderChild(), MeasurementDefaultCoderChild.self),
    ]
    for (name, object, own) in cases {
        let coderClass: AnyClass = object.classForCoder
        let archiverClass: AnyClass? = object.classForKeyedArchiver
        r.record("\(name).coderClassIsOwn", ObjectIdentifier(coderClass) == ObjectIdentifier(own))
        r.record("\(name).archiverClassIsOwn", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(own) } ?? false)
    }
}
