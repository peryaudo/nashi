// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_decode_fixture_password(_ r: Recorder) {
    // Exact XML emitted by the simulator in a_capture_xml_password, stored as base64.
    let fixture = """
    PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPCFET0NUWVBFIHBsaXN0IFBVQkxJQyAiLS8vQXBwbGUvL0RU
    RCBQTElTVCAxLjAvL0VOIiAiaHR0cDovL3d3dy5hcHBsZS5jb20vRFREcy9Qcm9wZXJ0eUxpc3QtMS4wLmR0ZCI+CjxwbGlzdCB2
    ZXJzaW9uPSIxLjAiPgo8ZGljdD4KCTxrZXk+JGFyY2hpdmVyPC9rZXk+Cgk8c3RyaW5nPk5TS2V5ZWRBcmNoaXZlcjwvc3RyaW5n
    PgoJPGtleT4kb2JqZWN0czwva2V5PgoJPGFycmF5PgoJCTxzdHJpbmc+JG51bGw8L3N0cmluZz4KCQk8ZGljdD4KCQkJPGtleT4k
    Y2xhc3M8L2tleT4KCQkJPGRpY3Q+CgkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJPGludGVnZXI+MTY8L2ludGVnZXI+CgkJCTwv
    ZGljdD4KCQkJPGtleT5fX25zdXJsY3JlZGVudGlhbF9wcm90b19wbGlzdDwva2V5PgoJCQk8ZGljdD4KCQkJCTxrZXk+Q0YkVUlE
    PC9rZXk+CgkJCQk8aW50ZWdlcj4yPC9pbnRlZ2VyPgoJCQk8L2RpY3Q+CgkJPC9kaWN0PgoJCTxkaWN0PgoJCQk8a2V5PiRjbGFz
    czwva2V5PgoJCQk8ZGljdD4KCQkJCTxrZXk+Q0YkVUlEPC9rZXk+CgkJCQk8aW50ZWdlcj4xNTwvaW50ZWdlcj4KCQkJPC9kaWN0
    PgoJCQk8a2V5Pk5TLmtleXM8L2tleT4KCQkJPGFycmF5PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8
    aW50ZWdlcj4zPC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50
    ZWdlcj40PC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdl
    cj41PC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj42
    PC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj43PC9p
    bnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj44PC9pbnRl
    Z2VyPgoJCQkJPC9kaWN0PgoJCQk8L2FycmF5PgoJCQk8a2V5Pk5TLm9iamVjdHM8L2tleT4KCQkJPGFycmF5PgoJCQkJPGRpY3Q+
    CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj45PC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJ
    CQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj4xMDwvaW50ZWdlcj4KCQkJCTwvZGljdD4KCQkJCTxkaWN0PgoJCQkJ
    CTxrZXk+Q0YkVUlEPC9rZXk+CgkJCQkJPGludGVnZXI+MTE8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8
    a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjEyPC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJPGtl
    eT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj4xMzwvaW50ZWdlcj4KCQkJCTwvZGljdD4KCQkJCTxkaWN0PgoJCQkJCTxrZXk+
    Q0YkVUlEPC9rZXk+CgkJCQkJPGludGVnZXI+MTQ8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCTwvYXJyYXk+CgkJPC9kaWN0PgoJ
    CTxzdHJpbmc+cGVyc2lzdGVuY2U8L3N0cmluZz4KCQk8c3RyaW5nPnVzZXJuYW1lPC9zdHJpbmc+CgkJPHN0cmluZz5fdmVyc2lv
    bjwvc3RyaW5nPgoJCTxzdHJpbmc+cGFzc3dvcmQ8L3N0cmluZz4KCQk8c3RyaW5nPmNyZWRLaW5kPC9zdHJpbmc+CgkJPHN0cmlu
    Zz5fa2luZDwvc3RyaW5nPgoJCTxpbnRlZ2VyPjI8L2ludGVnZXI+CgkJPHN0cmluZz5hcmNoaXZlLXVzZXI8L3N0cmluZz4KCQk8
    aW50ZWdlcj4zPC9pbnRlZ2VyPgoJCTxzdHJpbmc+Zml4dHVyZS1wYXNzd29yZDwvc3RyaW5nPgoJCTxpbnRlZ2VyPjA8L2ludGVn
    ZXI+CgkJPHN0cmluZz5jcmVkZW50aWFsPC9zdHJpbmc+CgkJPGRpY3Q+CgkJCTxrZXk+JGNsYXNzZXM8L2tleT4KCQkJPGFycmF5
    PgoJCQkJPHN0cmluZz5OU011dGFibGVEaWN0aW9uYXJ5PC9zdHJpbmc+CgkJCQk8c3RyaW5nPk5TRGljdGlvbmFyeTwvc3RyaW5n
    PgoJCQkJPHN0cmluZz5OU09iamVjdDwvc3RyaW5nPgoJCQk8L2FycmF5PgoJCQk8a2V5PiRjbGFzc25hbWU8L2tleT4KCQkJPHN0
    cmluZz5OU011dGFibGVEaWN0aW9uYXJ5PC9zdHJpbmc+CgkJPC9kaWN0PgoJCTxkaWN0PgoJCQk8a2V5PiRjbGFzc2VzPC9rZXk+
    CgkJCTxhcnJheT4KCQkJCTxzdHJpbmc+TlNVUkxDcmVkZW50aWFsPC9zdHJpbmc+CgkJCQk8c3RyaW5nPk5TT2JqZWN0PC9zdHJp
    bmc+CgkJCTwvYXJyYXk+CgkJCTxrZXk+JGNsYXNzbmFtZTwva2V5PgoJCQk8c3RyaW5nPk5TVVJMQ3JlZGVudGlhbDwvc3RyaW5n
    PgoJCTwvZGljdD4KCTwvYXJyYXk+Cgk8a2V5PiR0b3A8L2tleT4KCTxkaWN0PgoJCTxrZXk+cm9vdDwva2V5PgoJCTxkaWN0PgoJ
    CQk8a2V5PkNGJFVJRDwva2V5PgoJCQk8aW50ZWdlcj4xPC9pbnRlZ2VyPgoJCTwvZGljdD4KCTwvZGljdD4KCTxrZXk+JHZlcnNp
    b248L2tleT4KCTxpbnRlZ2VyPjEwMDAwMDwvaW50ZWdlcj4KPC9kaWN0Pgo8L3BsaXN0Pgo=
    """
    guard let data = Data(base64Encoded: fixture, options: .ignoreUnknownCharacters) else {
        r.record("decoded", false)
        return
    }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLCredential.self, from: data)
    r.record("decoded", decoded != nil)
    guard let value = decoded else { return }
    r.record("user", value.user)
    r.record("password", value.password)
    r.record("hasPassword", value.hasPassword)
    r.record("persistence", value.persistence.rawValue)
}
