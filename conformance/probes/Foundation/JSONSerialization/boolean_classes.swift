// SPDX-License-Identifier: Apache-2.0
// U7: Boolean identity, type encoding, and Bool bridging.
import Foundation
import ProbeKit

private func describe(_ error: Error) -> [String: Any] {
    let error = error as NSError
    var result: [String: Any] = [
        "domain": error.domain,
        "code": error.code,
        "userInfo": error.userInfo.mapValues { String(describing: $0) },
    ]
    if let index = error.userInfo["NSJSONSerializationErrorIndex"] as? NSNumber {
        result["index"] = index.intValue
    }
    return result
}

func probe_Foundation_JSONSerialization_boolean_classes(_ r: Recorder) {
    do {
        let object = try JSONSerialization.jsonObject(with: Data("[true,false,1]".utf8), options: [])
        let values = object as? NSArray
        let yes = NSNumber(value: true)
        let no = NSNumber(value: false)
        let parsedYes = values?.object(at: 0) as? NSNumber
        let parsedNo = values?.object(at: 1) as? NSNumber
        r.record("trueIdentity", parsedYes === yes)
        r.record("falseIdentity", parsedNo === no)
        r.record("trueType", parsedYes.map { String(cString: $0.objCType) })
        r.record("falseType", parsedNo.map { String(cString: $0.objCType) })
        r.record("trueCastsToBool", values?.object(at: 0) is Bool)
        r.record("oneCastsToBool", values?.object(at: 2) is Bool)
    } catch {
        r.record("error", describe(error))
    }
}
