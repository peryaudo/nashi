// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class ChallengeRecordingCoder: NSCoder {
    private let ancestors: [AnyObject]
    private(set) var calls: [String] = []

    init(ancestors: [AnyObject] = []) {
        self.ancestors = ancestors
        super.init()
    }

    override var allowsKeyedCoding: Bool { true }
    override var requiresSecureCoding: Bool { true }

    private func recordObject(_ value: Any?, call: String) {
        guard let value else {
            calls.append(call + " nil")
            return
        }
        let object = value as AnyObject
        calls.append(call + " " + NSStringFromClass(type(of: object)))
        if let dictionary = object as? NSDictionary {
            let keys = dictionary.allKeys.compactMap { $0 as? String }.sorted()
            calls.append("  string keys: " + keys.joined(separator: ", "))
        }
        guard let codable = object as? NSCoding else { return }
        guard !ancestors.contains(where: { $0 === object }) else {
            calls.append("  recursive reference")
            return
        }
        guard ancestors.count < 12 else {
            calls.append("  nesting limit")
            return
        }
        let nested = ChallengeRecordingCoder(ancestors: ancestors + [object])
        codable.encode(with: nested)
        calls.append(contentsOf: nested.calls.map { "  " + $0 })
    }

    override func encode(_ object: Any?) {
        recordObject(object, call: "encode(object)")
    }

    override func encode(_ object: Any?, forKey key: String) {
        recordObject(object, call: "encode(object) \(key)")
    }

    override func encodeConditionalObject(_ object: Any?, forKey key: String) {
        recordObject(object, call: "encodeConditionalObject \(key)")
    }

    override func encode(_ value: Bool, forKey key: String) {
        calls.append("encode(Bool) \(key) \(value)")
    }

    override func encode(_ value: Int, forKey key: String) {
        calls.append("encode(Int) \(key) \(value)")
    }

    override func encode(_ value: Int32, forKey key: String) {
        calls.append("encode(Int32) \(key) \(value)")
    }

    override func encode(_ value: Int64, forKey key: String) {
        calls.append("encode(Int64) \(key) \(value)")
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
        calls.append("encode(\(kind)) \(key) \(rounded)")
    }

    override func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) {
        calls.append("encodeBytes \(key) \(length)")
    }

    override func encodeBytes(_ bytes: UnsafeRawPointer?, length: Int) {
        calls.append("encodeBytes \(length)")
    }

    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        calls.append("encodeValue " + String(cString: type))
    }
}

private final class ArchiveSender: NSObject, URLAuthenticationChallengeSender, Sendable {
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
    func cancel(_ challenge: URLAuthenticationChallenge) {}
    func performDefaultHandling(for challenge: URLAuthenticationChallenge) {}
    func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge) {}
}

func probe_Foundation_URLCredential_a_record_calls_alternative_challenge_http_401_with_credential_and_error(_ r: Recorder) {
    let space = URLProtectionSpace(host: "login.example", port: 443,
        protocol: NSURLProtectionSpaceHTTPS, realm: nil, authenticationMethod: nil)
    let url = URL(string: "https://login.example/")!
    let response = HTTPURLResponse(url: url, statusCode: 403, httpVersion: nil, headerFields: nil)!
    let credential = URLCredential(user: "guest", password: "retry", persistence: .forSession)
    let error = NSError(domain: NSURLErrorDomain, code: -1001)
    let value = URLAuthenticationChallenge(protectionSpace: space, proposedCredential: credential,
        previousFailureCount: 2, failureResponse: response, error: error, sender: ArchiveSender())
    let coder = ChallengeRecordingCoder(ancestors: [value])
    value.encode(with: coder)
    r.record("calls", coder.calls)
}
