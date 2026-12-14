// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ChallengeRecordingCoder: NSCoder {
    private(set) var calls: [[String: Any]] = []

    override var allowsKeyedCoding: Bool { true }
    override var requiresSecureCoding: Bool { true }

    private func fields(_ dictionary: NSDictionary, depth: Int) -> [[String: Any]] {
        dictionary.allKeys.compactMap { $0 as? String }.sorted().map { key in
            ["key": key, "value": describe(dictionary[key], depth: depth + 1)]
        }
    }

    private func describe(_ value: Any?, depth: Int = 0) -> [String: Any] {
        guard let value else { return ["kind": "nil"] }
        guard depth < 16 else { return ["kind": "nesting limit"] }
        switch value {
        case let dictionary as NSDictionary:
            if let keys = dictionary["keys"] as? NSDictionary,
               let values = dictionary["vals"] as? NSDictionary {
                let entries = keys.allKeys.compactMap { $0 as? String }.compactMap { index -> (sourceKey: String, tag: Any?)? in
                    guard let key = keys[index] as? NSDictionary,
                          let sourceKey = key["valu"] as? String,
                          let value = values[index] as? NSDictionary else { return nil }
                    return (sourceKey, value["kind"])
                }
                return [
                    "kind": "dictionary",
                    "fieldNames": dictionary.allKeys.compactMap { $0 as? String }.sorted(),
                    "keyCount": describe(keys["count"], depth: depth + 1),
                    "valueCount": describe(values["count"], depth: depth + 1),
                    "entries": entries.sorted { $0.sourceKey < $1.sourceKey }.map {
                        ["sourceKey": $0.sourceKey, "valueTag": describe($0.tag, depth: depth + 1)]
                    }
                ]
            }
            return ["kind": "dictionary", "fields": fields(dictionary, depth: depth)]
        case let array as NSArray:
            return ["kind": "array", "values": array.map { describe($0, depth: depth + 1) }]
        case let string as NSString:
            return ["kind": "string", "value": string as String]
        case let number as NSNumber:
            // JSON serialization distinguishes boxed booleans from the integers 0 and 1.
            if let data = try? JSONSerialization.data(withJSONObject: [number]) {
                switch String(decoding: data, as: UTF8.self) {
                case "[true]": return ["kind": "boolean", "value": true]
                case "[false]": return ["kind": "boolean", "value": false]
                default: break
                }
            }
            let type = String(cString: number.objCType)
            if type == "f" || type == "d" {
                let real = number.doubleValue
                let scaled = real * 1_000_000
                if !real.isFinite { return ["kind": "real", "value": String(real)] }
                return ["kind": "real", "value": scaled.isFinite ? scaled.rounded() / 1_000_000 : real]
            }
            if type == "Q" {
                return ["kind": "integer", "value": String(number.uint64Value)]
            }
            return ["kind": "integer", "value": String(number.int64Value)]
        case let response as URLResponse:
            var result: [String: Any] = [
                "kind": "URLResponse",
                "url": describe(response.url?.absoluteString, depth: depth + 1),
                "mimeType": describe(response.mimeType, depth: depth + 1),
                "encoding": describe(response.textEncodingName, depth: depth + 1),
                "contentLength": response.expectedContentLength
            ]
            if let http = response as? HTTPURLResponse {
                result["kind"] = "HTTPURLResponse"
                result["status"] = http.statusCode
                result["headers"] = fields(http.allHeaderFields as NSDictionary, depth: depth)
            }
            return result
        case let url as URL:
            return ["kind": "URL", "value": url.absoluteString]
        case let data as NSData:
            var result: [String: Any] = ["kind": "data"]
            if let plist = try? PropertyListSerialization.propertyList(from: data as Data, options: [], format: nil) {
                result["propertyList"] = describe(plist, depth: depth + 1)
            } else {
                result["base64"] = (data as Data).base64EncodedString()
            }
            return result
        case is NSNull:
            return ["kind": "null"]
        default:
            return ["kind": "other"]
        }
    }

    private func recordObject(_ value: Any?, selector: String, key: String? = nil) {
        var call: [String: Any] = ["selector": selector, "value": describe(value)]
        if let key { call["key"] = key }
        calls.append(call)
    }

    override func encode(_ object: Any?) {
        recordObject(object, selector: "encodeObject:")
    }

    override func encode(_ object: Any?, forKey key: String) {
        recordObject(object, selector: "encodeObject:forKey:", key: key)
    }

    override func encodeConditionalObject(_ object: Any?, forKey key: String) {
        recordObject(object, selector: "encodeConditionalObject:forKey:", key: key)
    }

    override func encode(_ value: Bool, forKey key: String) {
        calls.append(["call": "encode(Bool) \(key) \(value)"])
    }

    override func encode(_ value: Int, forKey key: String) {
        calls.append(["call": "encode(Int) \(key) \(value)"])
    }

    override func encode(_ value: Int32, forKey key: String) {
        calls.append(["call": "encode(Int32) \(key) \(value)"])
    }

    override func encode(_ value: Int64, forKey key: String) {
        calls.append(["call": "encode(Int64) \(key) \(value)"])
    }

    override func encode(_ value: Float, forKey key: String) {
        recordReal(Double(value), kind: "Float", key: key)
    }

    override func encode(_ value: Double, forKey key: String) {
        recordReal(value, kind: "Double", key: key)
    }

    private func recordReal(_ value: Double, kind: String, key: String) {
        let scaled = value * 1_000_000
        let rounded = scaled.isFinite ? scaled.rounded() / 1_000_000 : value
        calls.append(["call": "encode(\(kind)) \(key) \(rounded)"])
    }

    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        calls.append(["call": "encodeBytes \(key) \(length)"])
    }

    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        calls.append(["call": "encodeBytes \(length)"])
    }

    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        calls.append(["call": "encodeValue " + String(cString: type)])
    }
}

private final class ArchiveSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_a_record_payload_alternative_challenge_error_two_short_strings(_ r: Recorder) {
    let space = URLProtectionSpace(host: "retry.example", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: nil)
    let error = NSError(domain: NSURLErrorDomain, code: -1013, userInfo: ["hint": "expired", "reason": "denied"])
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: nil,
        previousFailureCount: 2, failureResponse: nil, error: error, sender: ArchiveSender())
    let coder = ChallengeRecordingCoder()
    value.encode(with: coder)
    r.record("calls", coder.calls)
    r.record("userInfoKeys", error.userInfo.keys.sorted())
}
