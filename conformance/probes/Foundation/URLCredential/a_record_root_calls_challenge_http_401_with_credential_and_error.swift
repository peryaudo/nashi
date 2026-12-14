// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ChallengeRecordingCoder: NSCoder {
    private(set) var calls: [[String: Any]] = []

    override var allowsKeyedCoding: Bool { true }
    override var requiresSecureCoding: Bool { true }

    private func describe(_ value: Any?) -> [String: Any] {
        if let dictionary = value as? NSDictionary {
            return ["kind": "dictionary", "fields": dictionary.allKeys.compactMap { $0 as? String }.sorted()]
        }
        return ["kind": value == nil ? "nil" : "other"]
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

func probe_Foundation_URLCredential_a_record_root_calls_challenge_http_401_with_credential_and_error(_ r: Recorder) {
    let space = URLProtectionSpace(host: "archive.example", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: nil)
    let url = URL(string: "https://archive.example/")!
    let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: nil, headerFields: nil)!
    let credential = URLCredential(user: "archive", password: "example", persistence: .forSession)
    let error = NSError(domain: NSURLErrorDomain, code: -1013)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 2, failureResponse: response, error: error, sender: ArchiveSender())
    let coder = ChallengeRecordingCoder()
    value.encode(with: coder)
    r.record("calls", coder.calls)
}
