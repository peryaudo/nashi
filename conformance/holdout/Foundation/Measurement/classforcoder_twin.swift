// SPDX-License-Identifier: Apache-2.0
// classForCoder with and without an override, and of cluster instances.
import Foundation
import ProbeKit

class MeasurementTwinSubstituteRoot: NSObject {}
final class MeasurementTwinSubstituteLeaf: MeasurementTwinSubstituteRoot {
    override var classForCoder: AnyClass { MeasurementTwinSubstituteRoot.self }
}

func probe_Foundation_Measurement_classforcoder_twin(_ r: Recorder) {
    let cases: [(String, NSObject, AnyClass)] = [
        ("root", MeasurementTwinSubstituteRoot(), MeasurementTwinSubstituteRoot.self),
        ("leaf", MeasurementTwinSubstituteLeaf(), MeasurementTwinSubstituteRoot.self),
        ("set", NSMutableSet(), NSMutableSet.self),
        ("string", NSString(string: "a longer string for the twin"), NSString.self),
    ]
    for (name, object, expected) in cases {
        let coderClass: AnyClass = object.classForCoder
        let archiverClass: AnyClass? = object.classForKeyedArchiver
        r.record("\(name).coderClassMatches", ObjectIdentifier(coderClass) == ObjectIdentifier(expected))
        r.record("\(name).archiverClassMatches", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(expected) } ?? false)
    }
}
