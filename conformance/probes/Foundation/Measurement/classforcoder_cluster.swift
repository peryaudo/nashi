// SPDX-License-Identifier: Apache-2.0
// classForCoder of instances of Foundation class clusters: whether it is the public class.
import Foundation
import ProbeKit

func probe_Foundation_Measurement_classforcoder_cluster(_ r: Recorder) {
    let cases: [(String, NSObject, AnyClass)] = [
        ("array", NSArray(array: [1, 2]), NSArray.self),
        ("mutableArray", NSMutableArray(), NSMutableArray.self),
        ("dictionary", NSDictionary(), NSDictionary.self),
        ("mutableDictionary", NSMutableDictionary(), NSMutableDictionary.self),
        ("mutableString", NSMutableString(string: "abc"), NSMutableString.self),
        ("mutableData", NSMutableData(), NSMutableData.self),
        ("string", NSString(string: "ab"), NSString.self),
        ("set", NSSet(array: [1]), NSSet.self),
        ("mutableSet", NSMutableSet(array: [1]), NSMutableSet.self),
    ]
    for (name, object, publicClass) in cases {
        let coderClass: AnyClass = object.classForCoder
        r.record("\(name).coderClassIsPublic", ObjectIdentifier(coderClass) == ObjectIdentifier(publicClass))
    }
}
